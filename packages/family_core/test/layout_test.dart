import 'dart:math' as math;

import 'package:family_core/family_core.dart';
import 'package:family_core/testing.dart';
import 'package:glados/glados.dart';

void checkInvariants(FamilyGraph g, TreeLayout l, LayoutConfig c) {
  final byRow = <double, List<LayoutNode>>{};
  for (final n in l.nodes) {
    byRow.putIfAbsent(n.y, () => []).add(n);
  }
  for (final row in byRow.values) {
    row.sort((a, b) => a.x.compareTo(b.x));
    for (var i = 1; i < row.length; i++) {
      expect(
        row[i].x - row[i - 1].x,
        greaterThanOrEqualTo(c.nodeWidth - 0.01),
        reason: 'nodes ${row[i - 1].personId} and ${row[i].personId} overlap',
      );
    }
  }
  final pos = {for (final n in l.nodes) n.personId: n};
  for (final n in l.nodes) {
    for (final p in g.parentsOf(n.personId)) {
      final pn = pos[p];
      if (pn == null) continue;
      expect(n.y, greaterThan(pn.y), reason: '${n.personId} is not below parent $p');
    }
  }
  // Full siblings who are not married into the tree keep birth order left to right.
  for (final n in l.nodes) {
    final parents = g.parentsOf(n.personId).toSet();
    if (parents.isEmpty) continue;
    final sibs =
        l.nodes
            .where((m) => g.parentsOf(m.personId).toSet().containsAll(parents) && g.parentsOf(m.personId).length == parents.length)
            .where((m) => g.partnersOf(m.personId).where(pos.containsKey).every((p) => g.parentsOf(p).where(pos.containsKey).isEmpty))
            .toList()
          ..sort((a, b) => a.x.compareTo(b.x));
    for (var i = 1; i < sibs.length; i++) {
      final a = g[sibs[i - 1].personId]!.birth!;
      final b = g[sibs[i].personId]!.birth!;
      expect(a.sortKey, lessThanOrEqualTo(b.sortKey), reason: 'siblings ${sibs[i - 1].personId} and ${sibs[i].personId} out of order');
    }
  }
}

int crossings(TreeLayout l) {
  final bars = l.edges.where((e) => e.kind == EdgeKind.parentChild && e.points[0].$2 == e.points[1].$2).toList();
  final drops = l.edges.where((e) => e.kind == EdgeKind.parentChild && e.points[0].$1 == e.points[1].$1).toList();
  var count = 0;
  for (final b in bars) {
    final y = b.points[0].$2;
    for (final d in drops) {
      final top = math.min(d.points[0].$2, d.points[1].$2), bottom = math.max(d.points[0].$2, d.points[1].$2);
      final dx = d.points[0].$1;
      if (top < y - 0.5 && bottom > y + 0.5 && dx > b.points[0].$1 + 0.5 && dx < b.points[1].$1 - 0.5) count++;
    }
  }
  return count;
}

void main() {
  const config = LayoutConfig();

  test('design family: focus at origin, everyone placed, ancestors above', () {
    final g = designFamily().build();
    final l = TreeLayoutEngine(g).layout('aadi');
    expect(l.nodes.length, 12);
    final me = l.node('aadi')!;
    expect(me.x, 0);
    expect(me.y, 0);
    expect(l.node('ravi')!.y, lessThan(0));
    expect(l.node('diya')!.y, greaterThan(0));
    expect(l.node('saraswathi')!.x, lessThan(l.node('kamala')!.x), reason: 'father’s side on the left');
    checkInvariants(g, l, config);
  });

  test('collapse hides descendants and badges the count', () {
    final g = designFamily().build();
    final l = TreeLayoutEngine(g).layout('ravi', collapsed: {'aadi'});
    expect(l.node('diya'), isNull);
    expect(l.node('aadi')!.hiddenCount, 1);
  });

  test('side filter closes up the tree', () {
    final f = designFamily();
    final g = f.build();
    final rel = KinshipEngine(g).relationsFrom('aadi');
    final l = TreeLayoutEngine(g).layout('aadi', include: (id) => rel[id]?.side != FamilySide.mother);
    expect(l.node('kamala'), isNull);
    expect(l.node('lakshmi'), isNull);
    expect(l.node('saraswathi'), isNotNull);
  });

  test('remarriage and cousin marriage still lay out', () {
    final f = designFamily();
    f.person('second', Gender.female, born: 1975);
    f.marry('mohan', 'second', order: 1);
    f.person('c1', Gender.male, born: 1995);
    f.children(['mohan', 'second'], ['c1']);
    f.person('c2', Gender.female, born: 1996);
    f.children(['geetha'], ['c2']);
    f.marry('c1', 'c2');
    final g = f.build();
    final l = TreeLayoutEngine(g).layout('aadi');
    expect(l.nodes.length, g.length);
    checkInvariants(g, l, config);
  });

  Glados(any.intInRange(1, 100000)).test('random families keep layout invariants', (seed) {
    final (f, me) = randomFamily(120, seed: seed);
    final g = f.build();
    final l = TreeLayoutEngine(g).layout(me);
    checkInvariants(g, l, config);
  });

  test('1,000 people lay out in well under a second', () {
    final (f, me) = randomFamily(1000, seed: 7);
    final g = f.build();
    final sw = Stopwatch()..start();
    final l = TreeLayoutEngine(g).layout(me);
    sw.stop();
    expect(l.nodes, isNotEmpty);
    // The plan targets 50 ms on a phone in profile mode; this is a loose guard for CI.
    expect(sw.elapsedMilliseconds, lessThan(1000));
  });

  group('in-law parents', () {
    late FamilyGraph g;
    late TreeLayout l;
    setUp(() {
      final f = FamilyBuilder();
      f.person('father', Gender.male, born: 1950);
      f.person('mother', Gender.female, born: 1955);
      f.person('brother', Gender.male, born: 1984);
      f.person('me', Gender.male, born: 1988);
      f.person('brotherWife', Gender.female, born: 1986);
      f.person('brotherWifeFather', Gender.male, born: 1955);
      f.person('nephew', Gender.male, born: 2015);
      f.person('wife', Gender.female, born: 1990);
      f.person('wifeFather', Gender.male, born: 1960);
      f.person('wifeMother', Gender.female, born: 1964);
      f.person('wifeSister', Gender.female, born: 1994);
      f.marry('father', 'mother');
      f.children(['father', 'mother'], ['brother', 'me']);
      f.marry('brother', 'brotherWife');
      f.child('brotherWifeFather', 'brotherWife');
      f.children(['brother', 'brotherWife'], ['nephew']);
      f.marry('me', 'wife');
      f.marry('wifeFather', 'wifeMother');
      f.children(['wifeFather', 'wifeMother'], ['wife', 'wifeSister']);
      g = f.build();
      l = TreeLayoutEngine(g).layout('me');
    });

    test('invariants hold', () => checkInvariants(g, l, config));

    test('a sister-in-law’s parent sits nearer her than my parents do', () {
      final wife = l.node('brotherWife')!.x;
      expect((l.node('brotherWifeFather')!.x - wife).abs(), lessThan((l.node('father')!.x - wife).abs()));
    });

    test('family bars in a row never share a height where they overlap', () {
      final bars = l.edges
          .where((e) => e.kind == EdgeKind.parentChild && e.points.length == 2 && e.points[0].$2 == e.points[1].$2)
          .toList();
      for (var i = 0; i < bars.length; i++) {
        for (var j = i + 1; j < bars.length; j++) {
          final a = bars[i], b = bars[j];
          if (a.points[0].$2 != b.points[0].$2) continue;
          final overlap = math.min(a.points[1].$1, b.points[1].$1) - math.max(a.points[0].$1, b.points[0].$1);
          expect(overlap, lessThan(0), reason: 'two families share a bar at y=${a.points[0].$2}');
        }
      }
    });

    test('a single parent’s line starts below their label', () {
      final parent = l.node('brotherWifeFather')!;
      final labelBottom = parent.y - config.avatarSize / 2 + config.nodeHeight;
      final drop = l.edges.firstWhere((e) => e.kind == EdgeKind.parentChild && e.points[0].$1 == parent.x && e.points[0].$2 > parent.y);
      expect(drop.points[0].$2, greaterThanOrEqualTo(labelBottom));
    });
  });

  group('22-person family', () {
    late FamilyGraph g;
    late TreeLayout l;
    setUp(() {
      g = twoSidedFamily22().build();
      l = TreeLayoutEngine(g).layout('me');
    });

    double x(String id) => l.node(id)!.x;

    test('invariants hold', () => checkInvariants(g, l, config));

    test('each parent’s other children stay on their parent’s side', () {
      expect(x('fatherSister'), lessThan(x('father')), reason: 'Father’s sister sits on the father’s side');
      expect(x('motherBrother'), greaterThan(x('mother')), reason: 'Mother’s brother sits on the mother’s side');
    });

    test('in-law parents sit beside their own child, past the couple', () {
      expect(x('wifeFather'), greaterThan(x('mother')));
      expect(x('brotherWifeFather'), lessThan(x('father')));
    });

    test('no family’s line crosses another family’s bar', () {
      expect(crossings(l), 0);
    });
  });

  group('large in-law family', () {
    late FamilyGraph g;
    late TreeLayout l;
    setUp(() {
      g = largeInLawFamily().build();
      l = TreeLayoutEngine(g).layout('a-me');
    });

    test('everyone is placed without overlaps', () {
      expect(l.nodes.length, g.length);
      final rows = <double, List<double>>{};
      for (final n in l.nodes) {
        rows.putIfAbsent(n.y, () => []).add(n.x);
      }
      for (final xs in rows.values) {
        xs.sort();
        for (var i = 1; i < xs.length; i++) {
          expect(xs[i] - xs[i - 1], greaterThanOrEqualTo(config.nodeWidth - 0.01));
        }
      }
    });

    test('my elder brother stays right beside me, on the left', () {
      final brother = l.node('b-brother')!.x;
      expect(brother, lessThan(0));
      expect(brother, greaterThan(-2 * config.nodeWidth));
    });

    test('my parents are above us, not pulled towards the in-laws', () {
      expect(l.node('father')!.x.abs(), lessThan(3 * config.nodeWidth));
    });

    test('only the line to the in-laws crosses other families', () => expect(crossings(l), lessThanOrEqualTo(3)));

    test('it stays readable whoever is in the centre', () {
      final e = TreeLayoutEngine(g);
      for (final p in g.visiblePeople) {
        final t = e.layout(p.id);
        expect(t.nodes.length, g.length, reason: p.id);
        expect(crossings(t), lessThanOrEqualTo(6), reason: p.id);
        for (final parent in g.parentsOf(p.id)) {
          expect(t.node(parent)!.x.abs(), lessThan(2.5 * config.nodeWidth), reason: 'parents of ${p.id} in view');
        }
      }
    });

    test('collapsing one branch leaves the others in the same order', () {
      final e = TreeLayoutEngine(g);
      List<String> order(TreeLayout t, Set<String> ids) =>
          (t.nodes.where((n) => ids.contains(n.personId)).toList()..sort((a, b) => a.x.compareTo(b.x))).map((n) => n.personId).toList();
      final t = e.layout('a-me', collapsed: {'wpat-0'});
      final left = t.nodes.map((n) => n.personId).toSet();
      expect(left.length, lessThan(g.length));
      for (final y in t.nodes.map((n) => n.y).toSet()) {
        final row = t.nodes.where((n) => n.y == y).map((n) => n.personId).toSet();
        expect(order(t, row), order(l, row));
      }
    });
  });

  test('siblings without dates keep a consistent order around dated ones', () {
    final f = FamilyBuilder();
    f.person('b', Gender.male, born: 1986);
    f.person('m', Gender.female);
    f.person('a', Gender.male, born: 1990);
    f.person('c', Gender.male, birthOrder: 2);
    f.person('z', Gender.male, birthOrder: 1);
    final e = TreeLayoutEngine(f.build());
    expect(e.eldestFirst(['a', 'm', 'b']), ['b', 'a', 'm']);
    expect(e.eldestFirst(['c', 'z']), ['z', 'c']);
  });

  group('only the blood family, with partners', () {
    late FamilyGraph g;
    late TreeLayout l;
    setUp(() {
      g = largeInLawFamily().build();
      l = TreeLayoutEngine(g).layout('a-me', inLaws: false);
    });
    Set<String> shown(TreeLayout t) => t.nodes.map((n) => n.personId).toSet();

    test('my partner and my brother’s wife are shown, their parents are not', () {
      expect(shown(l), containsAll(['wife', 'brotherWife', 'father', 'pat-gf', 'mat-0-c', 'nephew']));
      expect(shown(l), isNot(contains('wifeFather')));
      expect(shown(l), isNot(contains('brotherWifeFather')));
    });

    test('a partner says how many of their own relatives are left out', () {
      expect(l.node('brotherWife')!.otherFamily, 1);
      final wife = l.node('wife')!.otherFamily;
      expect(wife, g.length - shown(l).length - 1);
      expect(l.node('father')!.otherFamily, 0);
      expect(l.node('a-me')!.otherFamily, 0);
    });

    test('centred on my partner, her family is drawn and mine is behind me', () {
      final t = TreeLayoutEngine(g).layout('wife', inLaws: false);
      expect(shown(t), containsAll(['wifeFather', 'wifeSister', 'wpat-gf', 'a-me']));
      expect(shown(t), isNot(contains('father')));
      expect(t.node('a-me')!.otherFamily, greaterThan(0));
      for (final y in t.nodes.map((n) => n.y).toSet()) {
        final xs = t.nodes.where((n) => n.y == y).map((n) => n.x).toList()..sort();
        for (var i = 1; i < xs.length; i++) {
          expect(xs[i] - xs[i - 1], greaterThanOrEqualTo(config.nodeWidth - 0.01));
        }
      }
    });

    test('no lines cross, whoever is in the centre', () {
      for (final p in g.visiblePeople) {
        expect(crossings(TreeLayoutEngine(g).layout(p.id, inLaws: false)), 0, reason: p.id);
      }
    });
  });
}
