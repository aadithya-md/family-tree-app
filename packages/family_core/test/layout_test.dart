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
}
