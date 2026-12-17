import 'entities.dart';

/// In-memory index over people and their direct edges. Deleted people are excluded;
/// hidden people stay so relationships through them still resolve.
class FamilyGraph {
  FamilyGraph({
    required Iterable<Person> people,
    required Iterable<ParentChild> parentChild,
    required Iterable<Partnership> partnerships,
    Iterable<SiblingLink> siblings = const [],
  }) {
    for (final p in people) {
      if (p.status != PersonStatus.deleted) _people[p.id] = p;
    }
    for (final e in parentChild) {
      if (!_people.containsKey(e.parentId) || !_people.containsKey(e.childId)) continue;
      _parentsOf.putIfAbsent(e.childId, () => []).add(e);
      _childrenOf.putIfAbsent(e.parentId, () => []).add(e);
    }
    for (final p in partnerships) {
      if (!_people.containsKey(p.personA) || !_people.containsKey(p.personB)) continue;
      _partnersOf.putIfAbsent(p.personA, () => []).add(p);
      _partnersOf.putIfAbsent(p.personB, () => []).add(p);
    }
    for (final list in _partnersOf.values) {
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
    for (final s in siblings) {
      if (!_people.containsKey(s.personA) || !_people.containsKey(s.personB)) continue;
      _siblingLinks.putIfAbsent(s.personA, () => []).add(s);
      _siblingLinks.putIfAbsent(s.personB, () => []).add(s);
    }
  }

  final Map<String, Person> _people = {};
  final Map<String, List<ParentChild>> _parentsOf = {};
  final Map<String, List<ParentChild>> _childrenOf = {};
  final Map<String, List<Partnership>> _partnersOf = {};
  final Map<String, List<SiblingLink>> _siblingLinks = {};

  Iterable<Person> get people => _people.values;
  Iterable<Person> get visiblePeople => _people.values.where((p) => p.status == PersonStatus.active);
  Person? operator [](String id) => _people[id];
  bool contains(String id) => _people.containsKey(id);
  int get length => _people.length;

  List<ParentChild> parentEdges(String id) => _parentsOf[id] ?? const [];
  List<ParentChild> childEdges(String id) => _childrenOf[id] ?? const [];
  List<Partnership> partnerships(String id) => _partnersOf[id] ?? const [];
  List<SiblingLink> siblingLinks(String id) => _siblingLinks[id] ?? const [];

  Iterable<String> parentsOf(String id) => parentEdges(id).map((e) => e.parentId);
  Iterable<String> childrenOf(String id) => childEdges(id).map((e) => e.childId);
  Iterable<String> partnersOf(String id) => partnerships(id).map((p) => p.other(id));

  /// Siblings through a shared parent, plus explicit sibling links. Value says whether the
  /// two share every known parent (full) or only some (half).
  Map<String, SiblingType> siblingsOf(String id) {
    final result = <String, SiblingType>{};
    final myParents = parentsOf(id).toSet();
    for (final parent in myParents) {
      for (final sib in childrenOf(parent)) {
        if (sib == id || result.containsKey(sib)) continue;
        final theirParents = parentsOf(sib).toSet();
        final full = myParents.length == theirParents.length && myParents.containsAll(theirParents);
        final viaStep =
            parentEdges(id).any((e) => e.parentId == parent && e.type == ParentType.step) ||
            parentEdges(sib).any((e) => e.parentId == parent && e.type == ParentType.step);
        result[sib] = viaStep ? SiblingType.step : (full ? SiblingType.full : SiblingType.half);
      }
    }
    for (final link in siblingLinks(id)) {
      result.putIfAbsent(link.other(id), () => link.type);
    }
    return result;
  }

  bool isAncestor(String ancestorId, String of) {
    final seen = <String>{};
    final stack = [...parentsOf(of)];
    while (stack.isNotEmpty) {
      final next = stack.removeLast();
      if (next == ancestorId) return true;
      if (seen.add(next)) stack.addAll(parentsOf(next));
    }
    return false;
  }

  Set<String> descendantsOf(String id) {
    final seen = <String>{};
    final stack = [...childrenOf(id)];
    while (stack.isNotEmpty) {
      final next = stack.removeLast();
      if (seen.add(next)) stack.addAll(childrenOf(next));
    }
    return seen;
  }

  Set<String> ancestorsOf(String id) {
    final seen = <String>{};
    final stack = [...parentsOf(id)];
    while (stack.isNotEmpty) {
      final next = stack.removeLast();
      if (seen.add(next)) stack.addAll(parentsOf(next));
    }
    return seen;
  }
}
