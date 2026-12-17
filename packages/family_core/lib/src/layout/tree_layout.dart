import 'dart:math' as math;

import '../model/entities.dart';
import '../model/family_graph.dart';
import '../kinship/relation_path.dart';

class LayoutConfig {
  const LayoutConfig({
    this.nodeWidth = 80,
    this.nodeHeight = 110,
    this.avatarSize = 56,
    this.partnerGap = 4,
    this.unitGap = 24,
    this.familyGap = 36,
    this.layerHeight = 160,
    this.sweeps = 3,
  });

  final double nodeWidth;
  final double nodeHeight;
  final double avatarSize;
  final double partnerGap;
  final double unitGap;

  /// Extra space between different families' children in a row.
  final double familyGap;
  final double layerHeight;
  final int sweeps;
}

class LayoutNode {
  LayoutNode({required this.personId, required this.x, required this.y, required this.generation, this.hiddenCount = 0});

  final String personId;

  /// Centre of the node's avatar, in layout coordinates.
  final double x;
  final double y;
  final int generation;

  /// People hidden below this node because it is collapsed.
  final int hiddenCount;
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

class _Unit {
  _Unit(this.members);
  final List<String> members;
  late int generation;
  double x = 0;
  int order = 0;
  String group = '';
  late String primary;
}

/// Hourglass layout around a focus person: ancestors above, descendants below, couples kept
/// together as units, siblings in birth order, and layer order refined by barycentre sweeps.
/// Positions come from order-preserving least-squares placement (pool adjacent violators), so
/// units never overlap and each sits as close as it can to its parents or children.
class TreeLayoutEngine {
  TreeLayoutEngine(this.graph, {this.config = const LayoutConfig()});

  final FamilyGraph graph;
  final LayoutConfig config;

  /// Blood-first visit order from the focus; lower means closer.
  Map<String, int> _visit = const {};
  Set<String> _focusAncestors = const {};

  TreeLayout layout(String focusId, {Set<String> collapsed = const {}, bool Function(String personId)? include}) {
    if (graph[focusId] == null) return TreeLayout.empty;
    bool allowed(String id) {
      final p = graph[id];
      if (p == null || p.status != PersonStatus.active) return false;
      return id == focusId || include == null || include(id);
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

    final (gen, visitIndex) = _generations(focusId, visible);
    _visit = visitIndex;
    _focusAncestors = graph.ancestorsOf(focusId);
    final units = _buildUnits(visible, gen, visitIndex);
    final unitOf = <String, _Unit>{
      for (final u in units)
        for (final m in u.members) m: u,
    };
    final layers = <int, List<_Unit>>{};
    for (final u in units) {
      layers.putIfAbsent(u.generation, () => []).add(u);
    }
    final gens = layers.keys.toList()..sort();

    // Initial order from the blood-first visit, which keeps families together.
    for (final g in gens) {
      layers[g]!.sort((a, b) => visitIndex[a.primary]!.compareTo(visitIndex[b.primary]!));
      _assignProvisionalX(layers[g]!);
    }

    final birthRank = _birthRanks(visible);
    for (var s = 0; s < config.sweeps; s++) {
      for (final g in gens.reversed.skip(1)) {
        _orderLayer(layers[g]!, (u) => _childBary(u, unitOf, visible) ?? _parentBary(u, unitOf, visible), birthRank, unitOf, visible);
      }
      for (final g in gens.skip(1)) {
        _orderLayer(layers[g]!, (u) => _parentBary(u, unitOf, visible) ?? _childBary(u, unitOf, visible), birthRank, unitOf, visible);
      }
    }

    // Father’s side goes on the left. The sweeps can settle on a mirror image of that; if so,
    // reverse every row before the final pass, which restores birth order within families.
    final focusParents = graph.parentEdges(focusId).where((e) => visible.contains(e.parentId)).map((e) => graph[e.parentId]!).toList();
    final father = focusParents.where((p) => p.gender == Gender.male).firstOrNull;
    final mother = focusParents.where((p) => p.gender == Gender.female).firstOrNull;
    if (father != null && mother != null) {
      double px(String id) => unitOf[id]!.x + _memberOffset(unitOf[id]!, id);
      // Compare the grandparents when both sides have them; their order drives everything below.
      double side(Person parent) {
        final gp = graph.parentsOf(parent.id).where(visible.contains).toList();
        return gp.isEmpty ? px(parent.id) : gp.map(px).reduce((a, b) => a + b) / gp.length;
      }

      final bothSides = graph.parentsOf(father.id).any(visible.contains) && graph.parentsOf(mother.id).any(visible.contains);
      if (bothSides ? side(father) > side(mother) : px(father.id) > px(mother.id)) {
        for (final g in gens) {
          final rev = layers[g]!.reversed.toList();
          layers[g]!
            ..clear()
            ..addAll(rev);
          for (final u in rev) {
            u.members.setAll(0, u.members.reversed.toList());
          }
          _assignProvisionalX(layers[g]!);
        }
      }
    }

    // Once families are settled, move in-law parents beside their child's new family and let the
    // rows below follow them.
    for (final g in gens.skip(1)) {
      _orderLayer(layers[g]!, (u) => _parentBary(u, unitOf, visible) ?? _childBary(u, unitOf, visible), birthRank, unitOf, visible);
    }
    for (final g in gens) {
      _placeInLawsBesideFamily(layers[g]!, unitOf, visible);
      _assignProvisionalX(layers[g]!);
    }
    for (final g in gens.skip(1)) {
      _orderLayer(
        layers[g]!,
        (u) => _parentBary(u, unitOf, visible) ?? _childBary(u, unitOf, visible),
        birthRank,
        unitOf,
        visible,
        inLaws: true,
      );
    }
    _orderCouplesByParents(units, unitOf, visible);
    _place(gens, layers, gen[focusId]!, unitOf, visible);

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
          ),
    ];
    final nodeById = {for (final n in nodes) n.personId: n};
    return TreeLayout(nodes: nodes, edges: _edges(nodeById, unitOf, visible), focusId: focusId);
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

  Map<String, int> _birthRanks(Set<String> visible) {
    final ids = visible.toList()
      ..sort((a, b) {
        final pa = graph[a]!, pb = graph[b]!;
        final older = isOlder(pa, pb);
        if (older == true) return -1;
        final younger = isOlder(pb, pa);
        if (younger == true) return 1;
        final ka = pa.birth?.sortKey, kb = pb.birth?.sortKey;
        if (ka != null && kb != null && ka != kb) return ka.compareTo(kb);
        return a.compareTo(b);
      });
    return {for (var i = 0; i < ids.length; i++) ids[i]: i};
  }

  /// When both partners have parents in the tree, each stands on the side of their own parents,
  /// so in-law parents sit above their child instead of across the other family.
  void _orderCouplesByParents(List<_Unit> units, Map<String, _Unit> unitOf, Set<String> visible) {
    double? parentX(String m) {
      final xs = [
        for (final p in graph.parentsOf(m))
          if (visible.contains(p) && unitOf[p] != null) unitOf[p]!.x + _memberOffset(unitOf[p]!, p),
      ];
      return xs.isEmpty ? null : xs.reduce((a, b) => a + b) / xs.length;
    }

    for (final u in units) {
      if (u.members.length != 2) continue;
      final a = parentX(u.members[0]), b = parentX(u.members[1]);
      if (a != null && b != null && a > b) {
        u.members.setAll(0, [u.members[1], u.members[0]]);
      }
    }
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

  /// Where the unit's parents are, averaged over members who have parents here; a couple whose
  /// two sides both have parents in the tree sits between the two families.
  double? _parentBary(_Unit u, Map<String, _Unit> unitOf, Set<String> visible) {
    final centres = <double>[];
    for (final m in u.members) {
      final xs = <double>[];
      for (final p in graph.parentsOf(m)) {
        final pu = unitOf[p];
        if (pu == null || !visible.contains(p)) continue;
        xs.add(pu.x + _memberOffset(pu, p));
      }
      if (xs.isEmpty) continue;
      centres.add(xs.reduce((a, b) => a + b) / xs.length - _memberOffset(u, m));
    }
    if (centres.isEmpty) return null;
    return centres.reduce((a, b) => a + b) / centres.length;
  }

  /// Where the unit's children are. In-law parents (no parents of their own here) anchor on the
  /// child who married into the tree, so they sit beside that couple rather than across cousins.
  double? _childBary(_Unit u, Map<String, _Unit> unitOf, Set<String> visible) {
    final xs = <double>[];
    final married = <double>[];
    for (final m in u.members) {
      for (final c in graph.childrenOf(m)) {
        final cu = unitOf[c];
        if (cu == null || !visible.contains(c) || cu.generation != u.generation + 1) continue;
        final x = cu.x + _memberOffset(cu, c) - _memberOffset(u, m);
        xs.add(x);
        if (cu.members.length > 1 && cu.members.any((o) => o != c && graph.parentsOf(o).any(visible.contains))) married.add(x);
      }
    }
    if (xs.isEmpty) return null;
    final hasParents = u.members.any((m) => graph.parentsOf(m).any(visible.contains));
    final use = !hasParents && married.isNotEmpty ? married : xs;
    return use.reduce((a, b) => a + b) / use.length;
  }

  /// Groups units into families (children of the same parents), orders families by where their
  /// parents are, and keeps each family in birth order. A couple with parents on both sides is a
  /// family of its own between the two, so each side's other children stay next to their parents.
  void _orderLayer(
    List<_Unit> layer,
    double? Function(_Unit) bary,
    Map<String, int> birthRank,
    Map<String, _Unit> unitOf,
    Set<String> visible, {
    bool inLaws = false,
  }) {
    for (final u in layer) {
      final keys = <String>{};
      for (final m in u.members) {
        final ps = graph.parentsOf(m).where(visible.contains).toList()..sort();
        if (ps.isNotEmpty) keys.add(ps.join(','));
      }
      u.group = keys.length == 1 ? keys.first : 'unit:${u.primary}';
    }
    final groups = <String, List<_Unit>>{};
    for (final u in layer) {
      groups.putIfAbsent(u.group, () => []).add(u);
    }
    final pos = <String, double>{};
    final first = <String, int>{};
    for (final e in groups.entries) {
      final xs = e.value.map((u) => bary(u) ?? u.x).toList();
      pos[e.key] = xs.reduce((a, b) => a + b) / xs.length;
      first[e.key] = e.value.map((u) => u.order).reduce((a, b) => a < b ? a : b);
    }
    final order = groups.keys.toList()
      ..sort((a, b) {
        final c = pos[a]!.compareTo(pos[b]!);
        return c != 0 ? c : first[a]!.compareTo(first[b]!);
      });
    layer
      ..clear()
      ..addAll([for (final g in order) ...(groups[g]!..sort((a, b) => birthRank[a.primary]!.compareTo(birthRank[b.primary]!)))]);
    if (inLaws) _placeInLawsBesideFamily(layer, unitOf, visible);
    _assignProvisionalX(layer);
  }

  /// In-law parents (no parents of their own here) stand right next to the parents of the person
  /// their child married, on that child's side of the couple, so their line to the couple stays
  /// short and never crosses a cousin's family.
  void _placeInLawsBesideFamily(List<_Unit> layer, Map<String, _Unit> unitOf, Set<String> visible) {
    final inLaws = layer.where((u) => !u.members.any((m) => graph.parentsOf(m).any(visible.contains))).toList();
    for (final u in inLaws) {
      // The focus's own ancestors keep the father-left, mother-right order.
      if (u.members.any(_focusAncestors.contains)) continue;
      _Unit? target;
      var after = true;
      for (final m in u.members) {
        for (final c in graph.childrenOf(m)) {
          final cu = unitOf[c];
          if (cu == null || !visible.contains(c) || cu.generation != u.generation + 1) continue;
          for (final o in cu.members.where((o) => o != c)) {
            final op = graph.parentsOf(o).where(visible.contains).toList();
            if (op.isEmpty) continue;
            final t = unitOf[op.first];
            // Only the family further from the focus moves; the nearer one keeps its place.
            if (t == null || t == u || t.generation != u.generation || (_visit[t.primary] ?? 0) > (_visit[u.primary] ?? 0)) continue;
            target = t;
            // The elder sibling's in-laws go on the left, the younger's on the right, matching
            // birth order; with no siblings, follow the couple's own order.
            final sibs = graph.siblingsOf(o).keys.where(visible.contains).map((id) => graph[id]!).toList();
            if (sibs.isEmpty) {
              after = cu.members.indexOf(c) > cu.members.indexOf(o);
            } else {
              final younger = sibs.where((sib) => isOlder(graph[o]!, sib) == true).length;
              after = younger * 2 < sibs.length;
            }
          }
        }
      }
      if (target == null) continue;
      layer.remove(u);
      final i = layer.indexOf(target);
      layer.insert(after ? i + 1 : i, u);
    }
  }

  double _gapBefore(List<_Unit> layer, int i) => config.unitGap + (i > 0 && layer[i].group != layer[i - 1].group ? config.familyGap : 0);

  void _assignProvisionalX(List<_Unit> layer) {
    var x = 0.0;
    for (var i = 0; i < layer.length; i++) {
      final u = layer[i];
      final w = _unitWidth(u);
      u.order = i;
      u.x = x + w / 2;
      x += w + (i + 1 < layer.length ? _gapBefore(layer, i + 1) : config.unitGap);
    }
  }

  void _place(List<int> gens, Map<int, List<_Unit>> layers, int focusGen, Map<String, _Unit> unitOf, Set<String> visible) {
    final above = gens.where((g) => g < focusGen).toList().reversed.toList();
    final below = gens.where((g) => g > focusGen).toList();
    for (var round = 0; round < 3; round++) {
      if (round > 0) {
        _isotonicPlace(layers[focusGen]!, (u) {
          final p = _parentBary(u, unitOf, visible);
          final c = _childBary(u, unitOf, visible);
          if (p != null && c != null) return (p + c) / 2;
          return p ?? c;
        });
      } else {
        _isotonicPlace(layers[focusGen]!, (_) => null);
      }
      for (final g in below) {
        _isotonicPlace(layers[g]!, (u) => _parentBary(u, unitOf, visible) ?? _childBary(u, unitOf, visible));
      }
      for (final g in above) {
        _isotonicPlace(layers[g]!, (u) => _childBary(u, unitOf, visible) ?? _parentBary(u, unitOf, visible));
      }
    }
  }

  /// Order-preserving placement closest (least squares) to each unit's desired centre.
  void _isotonicPlace(List<_Unit> layer, double? Function(_Unit) desired) {
    if (layer.isEmpty) return;
    final n = layer.length;
    final offset = List<double>.filled(n, 0);
    for (var i = 1; i < n; i++) {
      offset[i] = offset[i - 1] + _unitWidth(layer[i - 1]) / 2 + _gapBefore(layer, i) + _unitWidth(layer[i]) / 2;
    }
    final target = List<double>.filled(n, 0);
    final weight = List<double>.filled(n, 1);
    for (var i = 0; i < n; i++) {
      final d = desired(layer[i]);
      if (d != null) {
        target[i] = d - offset[i];
      } else {
        target[i] = layer[i].x - offset[i];
        weight[i] = 0.05;
      }
    }
    final blockValue = <double>[];
    final blockWeight = <double>[];
    final blockSize = <int>[];
    for (var i = 0; i < n; i++) {
      blockValue.add(target[i]);
      blockWeight.add(weight[i]);
      blockSize.add(1);
      while (blockValue.length > 1 && blockValue[blockValue.length - 2] > blockValue.last) {
        final w = blockWeight.removeLast();
        final v = blockValue.removeLast();
        final s = blockSize.removeLast();
        final pw = blockWeight.last;
        blockValue[blockValue.length - 1] = (blockValue.last * pw + v * w) / (pw + w);
        blockWeight[blockWeight.length - 1] = pw + w;
        blockSize[blockSize.length - 1] += s;
      }
    }
    var i = 0;
    for (var b = 0; b < blockValue.length; b++) {
      for (var k = 0; k < blockSize[b]; k++, i++) {
        layer[i].x = blockValue[b] + offset[i];
      }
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
