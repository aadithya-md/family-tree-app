import 'dart:math' as math;

import '../model/entities.dart';
import '../model/family_graph.dart';

class LayoutConfig {
  const LayoutConfig({
    this.nodeWidth = 80,
    this.nodeHeight = 110,
    this.avatarSize = 56,
    this.partnerGap = 4,
    this.unitGap = 24,
    this.familyGap = 36,
    this.layerHeight = 160,
  });

  final double nodeWidth;
  final double nodeHeight;
  final double avatarSize;
  final double partnerGap;
  final double unitGap;

  /// Extra space between different families' children in a row.
  final double familyGap;
  final double layerHeight;
}

class LayoutNode {
  LayoutNode({
    required this.personId,
    required this.x,
    required this.y,
    required this.generation,
    this.hiddenCount = 0,
    this.otherFamily = 0,
  });

  final String personId;

  /// Centre of the node's avatar, in layout coordinates.
  final double x;
  final double y;
  final int generation;

  /// People hidden below this node because it is collapsed.
  final int hiddenCount;

  /// For a partner: how many of their own relatives are left out, to be seen by centring on them.
  final int otherFamily;
}

enum EdgeKind { partner, parentChild, extra }

class LayoutEdge {
  const LayoutEdge(this.kind, this.points, {this.dashed = false});
  final EdgeKind kind;

  /// Polyline in layout coordinates; for [EdgeKind.extra] the endpoints of a curve.
  final List<(double, double)> points;
  final bool dashed;
}

class TreeLayout {
  const TreeLayout({required this.nodes, required this.edges, required this.focusId});

  static const empty = TreeLayout(nodes: [], edges: [], focusId: '');

  final List<LayoutNode> nodes;
  final List<LayoutEdge> edges;
  final String focusId;

  LayoutNode? node(String id) {
    for (final n in nodes) {
      if (n.personId == id) return n;
    }
    return null;
  }

  ({double left, double top, double right, double bottom}) bounds(LayoutConfig c) {
    if (nodes.isEmpty) return (left: 0, top: 0, right: 0, bottom: 0);
    var l = double.infinity, t = double.infinity, r = -double.infinity, b = -double.infinity;
    for (final n in nodes) {
      l = math.min(l, n.x - c.nodeWidth / 2);
      r = math.max(r, n.x + c.nodeWidth / 2);
      t = math.min(t, n.y - c.avatarSize / 2);
      b = math.max(b, n.y - c.avatarSize / 2 + c.nodeHeight);
    }
    return (left: l, top: t, right: r, bottom: b);
  }
}

/// How often one family's line runs across another's.
int lineCrossings(TreeLayout l) {
  final lines = l.edges.where((e) => e.kind == EdgeKind.parentChild);
  final bars = lines.where((e) => e.points[0].$2 == e.points[1].$2).toList();
  final drops = lines.where((e) => e.points[0].$1 == e.points[1].$1 && e.points[0].$2 != e.points[1].$2).toList();
  var count = 0;
  for (final b in bars) {
    final y = b.points[0].$2;
    final x0 = math.min(b.points[0].$1, b.points[1].$1), x1 = math.max(b.points[0].$1, b.points[1].$1);
    for (final d in drops) {
      final x = d.points[0].$1;
      final y0 = math.min(d.points[0].$2, d.points[1].$2), y1 = math.max(d.points[0].$2, d.points[1].$2);
      if (x > x0 + 1 && x < x1 - 1 && y > y0 + 1 && y < y1 - 1) count++;
    }
  }
  return count;
}

class _Unit {
  _Unit(this.members);
  final List<String> members;
  late int generation;
  double x = 0;
  _Side side = _Side.right;
  late String primary;
}

/// Hourglass layout around a focus person: ancestors above, descendants below, couples kept
/// together as units and siblings in birth order. Each family is laid out as a block, and blocks
/// are packed outwards from the focus's own family, so relatives by blood stay close together.
class TreeLayoutEngine {
  TreeLayoutEngine(this.graph, {this.config = const LayoutConfig()});

  final FamilyGraph graph;
  final LayoutConfig config;

  /// With [inLaws] false, only the focus's blood family is drawn (ancestors and everyone descended
  /// from them) with their partners; each partner's own family is left for when they are centred.
  TreeLayout layout(String focusId, {Set<String> collapsed = const {}, bool Function(String personId)? include, bool inLaws = true}) {
    if (graph[focusId] == null) return TreeLayout.empty;
    bool listed(String id) {
      final p = graph[id];
      if (p == null || p.status != PersonStatus.active) return false;
      return id == focusId || include == null || include(id);
    }

    final family = inLaws ? null : _bloodAndPartners(focusId, listed);
    bool allowed(String id) => listed(id) && (family == null || family.contains(id));
    final otherFamily = <String, int>{};
    if (family != null) {
      final blood = _blood(focusId, listed);
      for (final id in family.difference(blood)) {
        final n = _reachable(id, listed, family.difference({id})).length - 1;
        if (n > 0) otherFamily[id] = n;
      }
    }

    final reachableAll = _reachable(focusId, allowed, const {});
    final hiddenByCollapse = <String>{};
    final protectedIds = {focusId, ...graph.ancestorsOf(focusId)};
    for (final c in collapsed) {
      if (!reachableAll.contains(c)) continue;
      for (final d in graph.descendantsOf(c)) {
        if (!protectedIds.contains(d)) hiddenByCollapse.add(d);
      }
    }
    final visible = _reachable(focusId, allowed, hiddenByCollapse);
    final badge = <String, int>{};
    for (final c in collapsed) {
      if (!visible.contains(c)) continue;
      final before = _reachableFrom(c, reachableAll, const {}, downOnly: true);
      final after = _reachableFrom(c, visible, const {}, downOnly: true);
      final n = before.length - after.length;
      if (n > 0) badge[c] = n;
    }

    // Sides are chosen with everyone shown, so collapsing a branch doesn't move the others.
    final flips = _bestArrangement(focusId, reachableAll);
    return _arrange(focusId, visible, badge, flips, otherFamily).$1;
  }

  /// Tries the alternatives the placer leaves open, one at a time, and keeps each that gives fewer
  /// crossings and shorter lines.
  Set<String> _bestArrangement(String focusId, Set<String> visible) {
    var flips = <String>{};
    var (layout, open) = _arrange(focusId, visible, const {}, flips);
    var best = _cost(layout);
    var budget = visible.length <= 150 ? 160 : 12;
    var improved = true;
    while (improved && budget > 0) {
      improved = false;
      for (final choice in open.toList()) {
        if (budget-- <= 0) break;
        final trial = {...flips};
        if (!trial.remove(choice)) trial.add(choice);
        final (l, o) = _arrange(focusId, visible, const {}, trial);
        final c = _cost(l);
        if (c < best - 1) {
          best = c;
          flips = trial;
          open = o;
          improved = true;
        }
      }
    }
    return flips;
  }

  double _cost(TreeLayout l) {
    final x = {for (final n in l.nodes) n.personId: n.x};
    var cost = lineCrossings(l) * 1500.0;
    for (final e in l.edges) {
      cost += (e.points.first.$1 - e.points.last.$1).abs();
    }
    final near = {...graph.parentsOf(l.focusId), ...graph.childrenOf(l.focusId)};
    for (final p in graph.parentsOf(l.focusId)) {
      near.addAll(graph.childrenOf(p));
    }
    for (final id in near) {
      cost += 3 * (x[id] ?? 0).abs();
    }
    final seen = <String>{};
    for (final id in x.keys) {
      final parents = graph.parentsOf(id).where(x.containsKey).toList()..sort();
      if (parents.isEmpty || !seen.add(parents.join('|'))) continue;
      final kids = eldestFirst(graph.childrenOf(parents.first).where(x.containsKey));
      for (var i = 1; i < kids.length; i++) {
        if (x[kids[i]]! < x[kids[i - 1]]!) cost += 250;
      }
    }
    return cost;
  }

  /// The focus, their ancestors, and everyone descended from those ancestors.
  Set<String> _blood(String focusId, bool Function(String) allowed) {
    final up = <String>{focusId};
    final stack = [focusId];
    while (stack.isNotEmpty) {
      for (final p in graph.parentsOf(stack.removeLast())) {
        if (allowed(p) && up.add(p)) stack.add(p);
      }
    }
    final blood = {...up};
    final down = [...up];
    while (down.isNotEmpty) {
      final id = down.removeLast();
      for (final c in graph.childrenOf(id)) {
        if (allowed(c) && blood.add(c)) down.add(c);
      }
      // Siblings known only as siblings, with no parents entered.
      for (final s in graph.siblingLinks(id)) {
        final o = s.other(id);
        if (allowed(o) && blood.add(o)) down.add(o);
      }
    }
    return blood;
  }

  Set<String> _bloodAndPartners(String focusId, bool Function(String) allowed) {
    final blood = _blood(focusId, allowed);
    return {...blood, for (final id in blood) ...graph.partnersOf(id).where(allowed)};
  }

  (TreeLayout, Set<String>) _arrange(
    String focusId,
    Set<String> visible,
    Map<String, int> badge,
    Set<String> flips, [
    Map<String, int> otherFamily = const {},
  ]) {
    final (gen, visitIndex) = _generations(focusId, visible);
    final units = _buildUnits(visible, gen, visitIndex);
    final unitOf = <String, _Unit>{
      for (final u in units)
        for (final m in u.members) m: u,
    };
    final placer = _BlockPlacer(this, unitOf, visible, flips)..run(focusId, units);

    final memberX = <String, double>{};
    for (final u in units) {
      _memberPositions(u, memberX);
    }
    final focusX = memberX[focusId]!;
    final focusGen = gen[focusId]!;
    final nodes = [
      for (final u in units)
        for (final m in u.members)
          LayoutNode(
            personId: m,
            x: memberX[m]! - focusX,
            y: (u.generation - focusGen) * config.layerHeight,
            generation: u.generation - focusGen,
            hiddenCount: badge[m] ?? 0,
            otherFamily: otherFamily[m] ?? 0,
          ),
    ];
    final nodeById = {for (final n in nodes) n.personId: n};
    return (TreeLayout(nodes: nodes, edges: _edges(nodeById, unitOf, visible), focusId: focusId), placer.choices);
  }

  Set<String> _reachable(String start, bool Function(String) allowed, Set<String> excluded) {
    final seen = <String>{start};
    final stack = [start];
    while (stack.isNotEmpty) {
      final id = stack.removeLast();
      for (final n in _allNeighbours(id)) {
        if (excluded.contains(n) || !allowed(n)) continue;
        if (seen.add(n)) stack.add(n);
      }
    }
    return seen;
  }

  Set<String> _reachableFrom(String start, Set<String> within, Set<String> excluded, {bool downOnly = false}) {
    final seen = <String>{};
    final stack = [...graph.childrenOf(start).where(within.contains)];
    while (stack.isNotEmpty) {
      final id = stack.removeLast();
      if (!seen.add(id)) continue;
      stack.addAll(graph.childrenOf(id).where(within.contains));
      stack.addAll(graph.partnersOf(id).where(within.contains));
    }
    return seen;
  }

  Iterable<String> _allNeighbours(String id) sync* {
    yield* graph.parentsOf(id);
    yield* graph.childrenOf(id);
    yield* graph.partnersOf(id);
    for (final s in graph.siblingLinks(id)) {
      yield s.other(id);
    }
  }

  (Map<String, int>, Map<String, int>) _generations(String focusId, Set<String> visible) {
    final gen = <String, int>{focusId: 0};
    final visit = <String, int>{focusId: 0};
    var counter = 1;
    final blood = <String>[focusId];
    final later = <String>[];
    var head = 0;

    void touch(String id, int g, List<String> queue) {
      if (!visible.contains(id) || gen.containsKey(id)) return;
      gen[id] = g;
      visit[id] = counter++;
      queue.add(id);
    }

    while (head < blood.length || later.isNotEmpty) {
      if (head >= blood.length) {
        blood.add(later.removeAt(0));
        continue;
      }
      final id = blood[head++];
      final g = gen[id]!;
      final parents = graph.parentEdges(id).map((e) => graph[e.parentId]!).toList()
        ..sort((a, b) => _genderRank(a.gender).compareTo(_genderRank(b.gender)));
      for (final p in parents) {
        touch(p.id, g - 1, blood);
      }
      for (final s in graph.siblingLinks(id)) {
        touch(s.other(id), g, blood);
      }
      for (final c in graph.childrenOf(id)) {
        touch(c, g + 1, blood);
      }
      for (final p in graph.partnersOf(id)) {
        touch(p, g, later);
      }
    }

    // Children must sit below every parent: push down until consistent (the graph is acyclic).
    var changed = true;
    var guard = 0;
    while (changed && guard++ < visible.length + 2) {
      changed = false;
      for (final id in visible) {
        for (final e in graph.parentEdges(id)) {
          final pg = gen[e.parentId];
          if (pg == null) continue;
          if (gen[id]! <= pg) {
            gen[id] = pg + 1;
            changed = true;
          }
        }
      }
    }
    return (gen, visit);
  }

  int _genderRank(Gender g) => switch (g) {
    Gender.male => 0,
    Gender.female => 1,
    _ => 2,
  };

  List<_Unit> _buildUnits(Set<String> visible, Map<String, int> gen, Map<String, int> visit) {
    final assigned = <String>{};
    final units = <_Unit>[];
    final ids = visible.toList()..sort((a, b) => visit[a]!.compareTo(visit[b]!));
    for (final id in ids) {
      if (assigned.contains(id)) continue;
      final g = gen[id]!;
      final group = <String>{id};
      final stack = [id];
      while (stack.isNotEmpty) {
        final cur = stack.removeLast();
        for (final p in graph.partnersOf(cur)) {
          if (visible.contains(p) && gen[p] == g && !assigned.contains(p) && group.add(p)) stack.add(p);
        }
      }
      assigned.addAll(group);
      final unit = _Unit(_orderMembers(group, visit))..generation = g;
      final withParents = unit.members.where((m) => graph.parentsOf(m).any(visible.contains)).toList()
        ..sort((a, b) => visit[a]!.compareTo(visit[b]!));
      unit.primary = withParents.isNotEmpty
          ? withParents.first
          : (unit.members.toList()..sort((a, b) => visit[a]!.compareTo(visit[b]!))).first;
      units.add(unit);
    }
    return units;
  }

  /// Couples read husband then wife; with several partners the shared person sits in the middle,
  /// partners alternating right then left in partnership order.
  List<String> _orderMembers(Set<String> group, Map<String, int> visit) {
    if (group.length == 1) return group.toList();
    if (group.length == 2) {
      final l = group.toList()
        ..sort((a, b) {
          final c = _genderRank(graph[a]!.gender).compareTo(_genderRank(graph[b]!.gender));
          return c != 0 ? c : visit[a]!.compareTo(visit[b]!);
        });
      return l;
    }
    final hub =
        (group.toList()..sort((a, b) {
              final c = graph.partnersOf(b).where(group.contains).length.compareTo(graph.partnersOf(a).where(group.contains).length);
              return c != 0 ? c : visit[a]!.compareTo(visit[b]!);
            }))
            .first;
    final partners = graph.partnerships(hub).map((p) => p.other(hub)).where(group.contains).toList();
    final left = <String>[];
    final right = <String>[];
    for (var i = 0; i < partners.length; i++) {
      (i.isEven ? right : left).add(partners[i]);
    }
    final rest = group.where((m) => m != hub && !partners.contains(m)).toList()..sort((a, b) => visit[a]!.compareTo(visit[b]!));
    return [...rest, ...left.reversed, hub, ...right];
  }

  /// Eldest first. Dated siblings go by date, or by the manual order when dates can't tell; the
  /// rest take their manual order, then the order they were added. Comparing pairs directly isn't
  /// safe here: with some dates missing, "older than" doesn't form a consistent order.
  List<String> eldestFirst(Iterable<String> ids) {
    int byOrder(String a, String b) {
      final x = graph[a]!.birthOrder, y = graph[b]!.birthOrder;
      if (x != null && y != null && x != y) return x.compareTo(y);
      return a.compareTo(b);
    }

    final dated = ids.where((id) => graph[id]!.birth != null).toList()
      ..sort((a, b) {
        final x = graph[a]!.birth!, y = graph[b]!.birth!;
        if (x.year != y.year || (x.isPrecise && y.isPrecise)) {
          final c = x.sortKey.compareTo(y.sortKey);
          if (c != 0) return c;
        }
        return byOrder(a, b);
      });
    final result = [...dated];
    for (final id in ids.where((id) => graph[id]!.birth == null).toList()..sort(byOrder)) {
      final order = graph[id]!.birthOrder;
      final at = order == null ? -1 : result.indexWhere((o) => (graph[o]!.birthOrder ?? -1) > order);
      at < 0 ? result.add(id) : result.insert(at, id);
    }
    return result;
  }

  double _memberOffset(_Unit u, String member) {
    final i = u.members.indexOf(member);
    final w = _unitWidth(u);
    return -w / 2 + config.nodeWidth / 2 + i * (config.nodeWidth + config.partnerGap);
  }

  double _unitWidth(_Unit u) => u.members.length * config.nodeWidth + (u.members.length - 1) * config.partnerGap;

  void _memberPositions(_Unit u, Map<String, double> out) {
    for (final m in u.members) {
      out[m] = u.x + _memberOffset(u, m);
    }
  }

  List<LayoutEdge> _edges(Map<String, LayoutNode> nodes, Map<String, _Unit> unitOf, Set<String> visible) {
    final edges = <LayoutEdge>[];
    final r = config.avatarSize / 2;
    final drawnPartners = <String>{};
    for (final id in visible) {
      for (final p in graph.partnerships(id)) {
        final other = p.other(id);
        if (!nodes.containsKey(other)) continue;
        final key = ([id, other]..sort()).join('|');
        if (!drawnPartners.add(key)) continue;
        final a = nodes[id]!, b = nodes[other]!;
        final ua = unitOf[id]!, ub = unitOf[other]!;
        final adjacent = ua == ub && (ua.members.indexOf(id) - ua.members.indexOf(other)).abs() == 1;
        final left = a.x < b.x ? a : b;
        final right = a.x < b.x ? b : a;
        if (adjacent) {
          edges.add(LayoutEdge(EdgeKind.partner, [(left.x + r, left.y), (right.x - r, right.y)], dashed: !p.isCurrent));
        } else {
          edges.add(LayoutEdge(EdgeKind.extra, [(left.x, left.y - r), (right.x, right.y - r)], dashed: !p.isCurrent));
        }
      }
    }

    final byParents = <String, List<String>>{};
    for (final id in visible) {
      final ps = graph.parentsOf(id).where(nodes.containsKey).toList()..sort();
      if (ps.isEmpty) continue;
      byParents.putIfAbsent(ps.join('|'), () => []).add(id);
    }
    final buses = <_Bus>[];
    for (final entry in byParents.entries) {
      final parents = entry.key.split('|').map((p) => nodes[p]!).toList();
      final children = entry.value.map((c) => nodes[c]!).toList();
      final sameRow = parents.every((p) => p.y == parents.first.y);
      final pu = parents.map((p) => unitOf[p.personId]).toSet();
      if (!sameRow || pu.length > 1 && parents.length > 1) {
        for (final p in parents) {
          for (final c in children) {
            edges.add(LayoutEdge(EdgeKind.extra, [(p.x, p.y + r), (c.x, c.y - r)]));
          }
        }
        continue;
      }
      final originX = parents.map((p) => p.x).reduce((a, b) => a + b) / parents.length;
      // A couple's line drops from between them; a single parent's starts below their label.
      final originY = parents.length > 1 ? parents.first.y : parents.first.y - r + config.nodeHeight + 2;
      final normal = children.where((c) => c.generation == parents.first.generation + 1).toList();
      for (final c in children.where((c) => c.generation != parents.first.generation + 1)) {
        edges.add(LayoutEdge(EdgeKind.extra, [(originX, originY), (c.x, c.y - r)]));
      }
      if (normal.isEmpty) continue;
      final xs = normal.map((c) => c.x).toList()..sort();
      buses.add(
        _Bus(
          rowY: parents.first.y,
          originX: originX,
          originY: originY,
          left: math.min(xs.first, originX),
          right: math.max(xs.last, originX),
          children: normal,
          dashed: normal.every((c) => graph.parentEdges(c.personId).every((e) => e.type != ParentType.biological)),
        ),
      );
    }

    // Each family's bar gets its own height when it would overlap another family's bar in the
    // same row, so one family's children never look like another's.
    const laneGap = 9.0;
    final byRow = <double, List<_Bus>>{};
    for (final b in buses) {
      byRow.putIfAbsent(b.rowY, () => []).add(b);
    }
    for (final row in byRow.entries) {
      final top = row.key - r + config.nodeHeight + 8;
      final bottom = row.key + config.layerHeight - r - 8;
      final lanes = math.max(1, ((bottom - top) / laneGap).floor() + 1);
      final laneRight = List<double>.filled(lanes, -double.infinity);
      final list = row.value..sort((a, b) => a.left.compareTo(b.left));
      for (final b in list) {
        var lane = laneRight.indexWhere((right) => right < b.left - 6);
        if (lane < 0) {
          lane = 0;
          for (var i = 1; i < lanes; i++) {
            if (laneRight[i] < laneRight[lane]) lane = i;
          }
        }
        laneRight[lane] = b.right;
        final busY = top + lane * laneGap;
        edges.add(LayoutEdge(EdgeKind.parentChild, [(b.originX, b.originY), (b.originX, busY)], dashed: b.dashed));
        if (b.right - b.left > 0.5) {
          edges.add(LayoutEdge(EdgeKind.parentChild, [(b.left, busY), (b.right, busY)]));
        }
        for (final c in b.children) {
          final adopted = graph.parentEdges(c.personId).any((e) => e.type != ParentType.biological);
          edges.add(LayoutEdge(EdgeKind.parentChild, [(c.x, busY), (c.x, c.y - r)], dashed: adopted));
        }
      }
    }
    return edges;
  }
}

class _Bus {
  _Bus({
    required this.rowY,
    required this.originX,
    required this.originY,
    required this.left,
    required this.right,
    required this.children,
    required this.dashed,
  });
  final double rowY;
  final double originX;
  final double originY;
  final double left;
  final double right;
  final List<LayoutNode> children;
  final bool dashed;
}

enum _Side { left, right }

/// Units placed relative to each other, with the horizontal extent of every row.
class _Block {
  final units = <_Unit>[];
  final left = <int, double>{};
  final right = <int, double>{};

  void add(_Unit u, double width) {
    units.add(u);
    _extend(u.generation, u.x - width / 2, u.x + width / 2);
  }

  void _extend(int row, double l, double r) {
    left[row] = math.min(left[row] ?? l, l);
    right[row] = math.max(right[row] ?? r, r);
  }

  void shift(double dx) {
    for (final u in units) {
      u.x += dx;
    }
    left.updateAll((_, v) => v + dx);
    right.updateAll((_, v) => v + dx);
  }

  void absorb(_Block o) {
    units.addAll(o.units);
    for (final row in o.left.keys) {
      _extend(row, o.left[row]!, o.right[row]!);
    }
  }
}

/// Builds the drawing outwards from the focus: their parents' descendants first, then each
/// parent's own family on its side, then families joined only by marriage.
class _BlockPlacer {
  _BlockPlacer(this.engine, this.unitOf, this.visible, this.flips);

  /// Choices to make the other way round from the default, and every choice that came up.
  final Set<String> flips;
  final choices = <String>{};

  bool _flip(String kind, _Unit u) {
    final key = '$kind:${u.primary}';
    choices.add(key);
    return flips.contains(key);
  }

  final TreeLayoutEngine engine;
  final Map<String, _Unit> unitOf;
  final Set<String> visible;
  final _placed = <_Unit>{};

  FamilyGraph get graph => engine.graph;
  double get _gap => engine.config.unitGap;
  double get _familyGap => engine.config.unitGap + engine.config.familyGap;

  Iterable<String> _parents(String id) => graph.parentsOf(id).where(visible.contains);
  double _x(String id) => unitOf[id]!.x + engine._memberOffset(unitOf[id]!, id);
  bool _hasParents(_Unit u) => u.members.any((m) => _parents(m).isNotEmpty);

  void run(String focusId, List<_Unit> units) {
    final own = unitOf[focusId]!;
    final parentUnits = _parents(focusId).map((p) => unitOf[p]!).toSet();
    final root = parentUnits.length == 1 ? parentUnits.first : own;
    final all = _family(root, null, near: root == own ? null : focusId);
    _climb(all, root, null);
    _attachInLaws(all, simpleOnly: false);
    for (final u in units) {
      if (_placed.contains(u)) continue;
      final rest = _family(u, _Side.right);
      _climb(rest, u, _Side.right);
      _attachInLaws(rest, simpleOnly: false);
      _pack(all, rest, _Side.right);
    }
  }

  /// A unit, its descendants, and the small in-law families that fit beside them.
  _Block _family(_Unit u, _Side? side, {String? near}) {
    final b = _descend(u, side, near: near);
    _attachInLaws(b, simpleOnly: true, root: u);
    return b;
  }

  /// Parents stand over the middle of their children, but in a long row of siblings they stay
  /// within sight of the one leading to the focus.
  double _over(double middle, String? child) {
    if (child == null) return middle;
    final reach = engine.config.nodeWidth * 1.4;
    return middle.clamp(_x(child) - reach, _x(child) + reach);
  }

  _Block _descend(_Unit u, _Side? side, {String? near}) {
    _placed.add(u);
    if (side != null) u.side = side;
    final kids = engine.eldestFirst({for (final m in u.members) ...graph.childrenOf(m).where(visible.contains)});
    final own = <(String, _Unit)>[];
    for (final k in kids) {
      if (_placed.add(unitOf[k]!)) own.add((k, unitOf[k]!));
    }
    final block = _Block();
    for (var i = 0; i < own.length; i++) {
      final (kid, cu) = own[i];
      final outer = side ?? (i * 2 + 1 < own.length ? _Side.left : _Side.right);
      _faceInLaw(cu, kid, outer);
      final cb = _descend(cu, outer);
      if (i > 0) cb.shift(_clearance(block, cb, _Side.right, _gap));
      block.absorb(cb);
    }
    u.x = own.isEmpty ? 0 : _over((_x(own.first.$1) + _x(own.last.$1)) / 2, near);
    block.add(u, engine._unitWidth(u));
    return block;
  }

  /// A partner with parents of their own stands on the outer side, towards them, or towards the
  /// tab that leads to them when they aren't drawn.
  void _faceInLaw(_Unit u, String blood, _Side outer) {
    if (u.members.length != 2) return;
    final other = u.members.firstWhere((m) => m != blood);
    if (graph.parentsOf(other).isEmpty) return;
    final left = (outer == _Side.left) != _flip('face', u);
    u.members.setAll(0, left ? [other, blood] : [blood, other]);
  }

  /// How far [b] must move to clear [a] on [side] in every row they share.
  double _clearance(_Block a, _Block b, _Side side, double gap) {
    double? dx;
    for (final row in b.left.keys) {
      if (!a.left.containsKey(row)) continue;
      if (side == _Side.right) {
        final d = a.right[row]! + gap - b.left[row]!;
        dx = dx == null ? d : math.max(dx, d);
      } else {
        final d = a.left[row]! - gap - b.right[row]!;
        dx = dx == null ? d : math.min(dx, d);
      }
    }
    return dx ?? 0;
  }

  void _pack(_Block a, _Block b, _Side side) {
    b.shift(_clearance(a, b, side, _familyGap));
    a.absorb(b);
  }

  /// Adds the ancestors of [u]. With parents on both sides, the left partner's family goes left
  /// and the right partner's goes right; with one side only, elder siblings go left and younger
  /// ones right. [side] is set once a family has to stay on one side.
  void _climb(_Block all, _Unit u, _Side? side) {
    final up = [
      for (final m in u.members)
        if (_parents(m).any((p) => !_placed.contains(unitOf[p]))) m,
    ];
    if (up.length > 1) {
      if (side != null && _flip('split', u)) side = null;
      // On a forced side the nearer partner's family goes first, so the other's line passes over it.
      if ((side == _Side.right) != _flip('order', u)) up.setAll(0, up.reversed.toList());
    }
    final leftmost = up.isEmpty ? null : u.members.firstWhere(up.contains);
    for (final m in up) {
      final s = side ?? (up.length < 2 ? null : (m == leftmost ? _Side.left : _Side.right));
      for (final pu in _parents(m).map((p) => unitOf[p]!).toSet()) {
        if (!_placed.add(pu)) continue;
        _addParents(all, pu, m, s);
        _climb(all, pu, s);
      }
    }
  }

  void _addParents(_Block all, _Unit pu, String child, _Side? side) {
    final kids = engine.eldestFirst({for (final m in pu.members) ...graph.childrenOf(m).where(visible.contains)});
    final sibs = kids.where((c) => !_placed.contains(unitOf[c])).toList();
    final byAge = side == null || sibs.isNotEmpty && _flip('siblings', pu);
    bool goesLeft(String c) => byAge ? kids.indexOf(c) < kids.indexOf(child) : side == _Side.left;
    // Pack outwards from the child already placed.
    final order = [
      for (final c in sibs.reversed)
        if (goesLeft(c)) (c, _Side.left),
      for (final c in sibs)
        if (!goesLeft(c)) (c, _Side.right),
    ];
    for (final (c, s) in order) {
      final cu = unitOf[c]!;
      if (_placed.contains(cu)) continue;
      _faceInLaw(cu, c, s);
      _pack(all, _family(cu, s), s);
    }
    final xs = [
      for (final m in pu.members)
        for (final c in graph.childrenOf(m))
          if (visible.contains(c)) _x(c),
    ];
    pu.x = _over((xs.reduce(math.min) + xs.reduce(math.max)) / 2, child);
    pu.side = side ?? _Side.right;
    final own = _Block()..add(pu, engine._unitWidth(pu));
    if (all.left.containsKey(pu.generation)) {
      final right = _clearance(all, own, _Side.right, _familyGap);
      final left = _clearance(all, own, _Side.left, _familyGap);
      if (right > 0 && left < 0) own.shift((side ?? _Side.right) == _Side.right ? right : left);
    }
    all.absorb(own);
  }

  /// Families joined by marriage. Small ones, whose parents have no parents here, sit right
  /// beside the couple's own family; larger ones go outside everything else.
  void _attachInLaws(_Block all, {required bool simpleOnly, _Unit? root}) {
    var again = true;
    while (again) {
      again = false;
      final joins = <(String, _Unit, _Side)>[
        for (final u in all.units)
          if (u != root)
            for (final m in u.members)
              for (final p in _parents(m))
                if (!_placed.contains(unitOf[p]) && !(simpleOnly && _hasParents(unitOf[p]!))) (m, unitOf[p]!, u.side),
      ]..sort((a, b) => _x(a.$1).abs().compareTo(_x(b.$1).abs()));
      for (final (m, pu, preferred) in joins) {
        if (_placed.contains(pu)) continue;
        final side = _flip('side', pu) ? (preferred == _Side.left ? _Side.right : _Side.left) : preferred;
        // With no other children, the parents can stand straight above their child.
        final b = _family(pu, side);
        if (!simpleOnly) _climb(b, pu, side);
        var dx = _clearance(all, b, side, _familyGap);
        if (b.units.length == 1) {
          final above = _x(m) - pu.x;
          dx = side == _Side.right ? math.max(dx, above) : math.min(dx, above);
        }
        b.shift(dx);
        all.absorb(b);
        again = true;
      }
    }
  }
}
