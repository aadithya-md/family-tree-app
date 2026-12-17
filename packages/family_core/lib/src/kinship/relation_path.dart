import 'package:collection/collection.dart';

import '../model/entities.dart';
import '../model/family_graph.dart';

enum StepKind { parent, child, sibling, partner }

enum FamilySide { father, mother, own, none }

class PathStep {
  const PathStep({
    required this.kind,
    required this.personId,
    required this.gender,
    this.parentType,
    this.siblingType,
    this.elder,
    this.former = false,
  });

  final StepKind kind;
  final String personId;
  final Gender gender;
  final ParentType? parentType;
  final SiblingType? siblingType;

  /// For sibling steps: whether the reached person is older than the previous one; null when unknown.
  final bool? elder;

  /// For partner steps: the partnership has ended.
  final bool former;

  bool get isMale => gender == Gender.male;
  bool get isFemale => gender == Gender.female;
}

class Relation {
  const Relation({required this.viewerId, required this.targetId, required this.steps, this.targetElderThanViewer});

  final String viewerId;
  final String targetId;
  final List<PathStep> steps;

  /// Whether the target is older than the viewer; used for same-generation cousin terms.
  final bool? targetElderThanViewer;

  bool get isSelf => steps.isEmpty;

  bool get isBlood => steps.every((s) => s.kind != StepKind.partner);

  FamilySide get side {
    if (steps.isEmpty) return FamilySide.own;
    final first = steps.first;
    if (first.kind == StepKind.parent) {
      return switch (first.gender) {
        Gender.male => FamilySide.father,
        Gender.female => FamilySide.mother,
        _ => FamilySide.none,
      };
    }
    return FamilySide.own;
  }

  /// Net generation offset: negative for ancestors.
  int get generation {
    var g = 0;
    for (final s in steps) {
      if (s.kind == StepKind.parent) g--;
      if (s.kind == StepKind.child) g++;
    }
    return g;
  }
}

/// Elder-or-younger between two people: dates when precise enough, else manual birth order.
bool? isOlder(Person a, Person than) {
  final ab = a.birth;
  final bb = than.birth;
  if (ab != null && bb != null) {
    final before = ab.isBefore(bb);
    if (before != null) return before;
    final after = bb.isBefore(ab);
    if (after != null) return !after;
  }
  if (a.birthOrder != null && than.birthOrder != null && a.birthOrder != than.birthOrder) {
    return a.birthOrder! < than.birthOrder!;
  }
  return null;
}

/// Finds the preferred path from a viewer to everyone reachable. Steps cost 10 each, partner
/// steps 15, so blood paths win over in-law paths of the same length.
class KinshipEngine {
  KinshipEngine(this.graph);

  final FamilyGraph graph;

  static const _bloodCost = 10;
  static const _partnerCost = 15;

  Map<String, Relation> relationsFrom(String viewerId) {
    final viewer = graph[viewerId];
    if (viewer == null) return const {};
    final dist = <String, int>{viewerId: 0};
    final prev = <String, (String, PathStep)>{};
    final queue = PriorityQueue<(int, int, String)>((a, b) {
      final c = a.$1.compareTo(b.$1);
      return c != 0 ? c : a.$2.compareTo(b.$2);
    });
    var seq = 0;
    queue.add((0, seq++, viewerId));
    final done = <String>{};

    while (queue.isNotEmpty) {
      final (d, _, id) = queue.removeFirst();
      if (!done.add(id)) continue;
      final cur = graph[id]!;
      for (final (next, step, cost) in _neighbours(cur)) {
        final nd = d + cost;
        if (nd < (dist[next] ?? 1 << 30)) {
          dist[next] = nd;
          prev[next] = (id, step);
          queue.add((nd, seq++, next));
        }
      }
    }

    final result = <String, Relation>{};
    for (final target in done) {
      final steps = <PathStep>[];
      var at = target;
      while (at != viewerId) {
        final (from, step) = prev[at]!;
        steps.add(step);
        at = from;
      }
      result[target] = Relation(
        viewerId: viewerId,
        targetId: target,
        steps: steps.reversed.toList(growable: false),
        targetElderThanViewer: target == viewerId ? null : isOlder(graph[target]!, viewer),
      );
    }
    return result;
  }

  Relation? relation(String viewerId, String targetId) => relationsFrom(viewerId)[targetId];

  Iterable<(String, PathStep, int)> _neighbours(Person cur) sync* {
    for (final e in graph.parentEdges(cur.id)) {
      final p = graph[e.parentId]!;
      yield (p.id, PathStep(kind: StepKind.parent, personId: p.id, gender: p.gender, parentType: e.type), _bloodCost);
    }
    final siblings = graph.siblingsOf(cur.id).entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    for (final entry in siblings) {
      final s = graph[entry.key]!;
      yield (
        s.id,
        PathStep(kind: StepKind.sibling, personId: s.id, gender: s.gender, siblingType: entry.value, elder: isOlder(s, cur)),
        _bloodCost,
      );
    }
    for (final e in graph.childEdges(cur.id)) {
      final c = graph[e.childId]!;
      yield (c.id, PathStep(kind: StepKind.child, personId: c.id, gender: c.gender, parentType: e.type), _bloodCost);
    }
    for (final p in graph.partnerships(cur.id)) {
      final other = graph[p.other(cur.id)]!;
      yield (
        other.id,
        PathStep(
          kind: StepKind.partner,
          personId: other.id,
          gender: other.gender,
          former: !p.isCurrent && p.status != PartnershipStatus.widowed,
        ),
        _partnerCost,
      );
    }
  }
}
