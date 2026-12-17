import 'entities.dart';
import 'family_graph.dart';

class ValidationError {
  const ValidationError(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Rules checked before an edge is written, and again after sync applies remote changes.
class GraphValidator {
  const GraphValidator(this.graph);
  final FamilyGraph graph;

  ValidationError? checkParentChild(String parentId, String childId, ParentType type) {
    if (parentId == childId) return const ValidationError('A person can’t be their own parent.');
    final parent = graph[parentId];
    final child = graph[childId];
    if (parent == null || child == null) return const ValidationError('That person is no longer in the tree.');
    if (graph.parentEdges(childId).any((e) => e.parentId == parentId)) {
      return ValidationError('${parent.displayName} is already a parent of ${child.displayName}.');
    }
    if (parentId == childId || graph.isAncestor(childId, parentId)) {
      return ValidationError('${child.displayName} is already an ancestor of ${parent.displayName}, so this would make a loop.');
    }
    if (type == ParentType.biological) {
      final bio = graph.parentEdges(childId).where((e) => e.type == ParentType.biological).length;
      if (bio >= 2) {
        return ValidationError('${child.displayName} already has two birth parents. Choose step, adopted or guardian instead.');
      }
    }
    final pb = parent.birth;
    final cb = child.birth;
    if (pb != null && cb != null && pb.isPrecise && cb.isPrecise && cb.isBefore(pb) == true) {
      return ValidationError('${parent.displayName} was born after ${child.displayName}.');
    }
    return null;
  }

  ValidationError? checkPartnership(String a, String b) {
    if (a == b) return const ValidationError('A person can’t be their own partner.');
    if (graph[a] == null || graph[b] == null) return const ValidationError('That person is no longer in the tree.');
    if (graph.partnersOf(a).contains(b)) {
      return ValidationError('${graph[a]!.displayName} and ${graph[b]!.displayName} are already partners.');
    }
    if (graph.isAncestor(a, b) || graph.isAncestor(b, a)) {
      return const ValidationError('A partnership with a direct ancestor isn’t allowed.');
    }
    return null;
  }

  ValidationError? checkSibling(String a, String b) {
    if (a == b) return const ValidationError('A person can’t be their own sibling.');
    if (graph.siblingsOf(a).containsKey(b)) {
      return ValidationError('${graph[a]!.displayName} and ${graph[b]!.displayName} are already siblings.');
    }
    if (graph.isAncestor(a, b) || graph.isAncestor(b, a)) {
      return const ValidationError('An ancestor can’t also be a sibling.');
    }
    return null;
  }

  /// Every rule over the whole graph, for checking after remote changes are merged.
  List<ValidationError> checkAll() {
    final errors = <ValidationError>[];
    for (final p in graph.people) {
      final bio = graph.parentEdges(p.id).where((e) => e.type == ParentType.biological).length;
      if (bio > 2) errors.add(ValidationError('${p.displayName} has $bio birth parents.'));
      if (graph.isAncestor(p.id, p.id)) errors.add(ValidationError('${p.displayName} is their own ancestor.'));
    }
    return errors;
  }
}
