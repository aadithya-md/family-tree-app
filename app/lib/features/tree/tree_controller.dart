import 'package:family_core/family_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

enum SideFilter { everyone, father, mother }

class TreeViewState {
  const TreeViewState({this.focusId, this.side = SideFilter.everyone, this.collapsed = const {}, this.history = const []});

  /// Null means “me”.
  final String? focusId;
  final SideFilter side;
  final Set<String> collapsed;

  /// Earlier centres, for the back button; null entries are “me”.
  final List<String?> history;

  TreeViewState copyWith({SideFilter? side, Set<String>? collapsed}) =>
      TreeViewState(focusId: focusId, side: side ?? this.side, collapsed: collapsed ?? this.collapsed, history: history);
}

class TreeViewController extends Notifier<TreeViewState> {
  @override
  TreeViewState build() => const TreeViewState();

  /// Centres the tree on someone and shows everyone again, since sides belong to the old centre.
  /// Going back to “me” starts afresh.
  void focusOn(String? personId) {
    if (personId == null) {
      state = const TreeViewState();
    } else if (personId != state.focusId) {
      state = TreeViewState(focusId: personId, history: [...state.history, state.focusId]);
    }
  }

  void back() {
    if (state.history.isEmpty) return;
    state = TreeViewState(focusId: state.history.last, history: state.history.sublist(0, state.history.length - 1));
  }

  void setSide(SideFilter s) => state = state.copyWith(side: s);

  void toggleCollapsed(String personId) {
    final next = {...state.collapsed};
    if (!next.remove(personId)) next.add(personId);
    state = state.copyWith(collapsed: next);
  }
}

final treeViewProvider = NotifierProvider<TreeViewController, TreeViewState>(TreeViewController.new);

class TreeModel {
  const TreeModel({required this.layout, required this.kinship, required this.focusId, required this.config, required this.focusRelations});
  final TreeLayout layout;
  final Kinship kinship;
  final String focusId;
  final LayoutConfig config;

  /// Relations from the centred person. Sides and branch colours follow them; labels stay what
  /// “me” calls each person.
  final Map<String, Relation> focusRelations;

  bool get focusIsMe => focusId == kinship.viewerId;

  FamilySide side(String id) => focusRelations[id]?.side ?? FamilySide.none;
}

/// Whether a person belongs in a side view from the centred person: that parent's side, plus the
/// centred person's own household (partner, children, siblings), but not a partner's relatives.
bool inSideView(Relation? r, SideFilter filter) {
  if (filter == SideFilter.everyone || r == null) return true;
  if (r.isSelf) return true;
  final want = filter == SideFilter.father ? FamilySide.father : FamilySide.mother;
  if (r.side == want) return true;
  return r.side == FamilySide.own && r.steps.every((s) => s.kind != StepKind.parent);
}

const treeConfig = LayoutConfig();

final treeModelProvider = Provider<AsyncValue<TreeModel?>>((ref) {
  final kin = ref.watch(kinshipProvider);
  final view = ref.watch(treeViewProvider);
  return kin.whenData((k) {
    final me = k.viewerId;
    if (me == null) return null;
    final focus = view.focusId != null && k.graph[view.focusId!]?.status == PersonStatus.active ? view.focusId! : me;
    final fromFocus = focus == me ? k.relations : KinshipEngine(k.graph).relationsFrom(focus);
    final include = view.side == SideFilter.everyone ? null : (String id) => inSideView(fromFocus[id], view.side);
    final layout = TreeLayoutEngine(k.graph, config: treeConfig).layout(focus, collapsed: view.collapsed, include: include, inLaws: false);
    return TreeModel(layout: layout, kinship: k, focusId: focus, config: treeConfig, focusRelations: fromFocus);
  });
});
