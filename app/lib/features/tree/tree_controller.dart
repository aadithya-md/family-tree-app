import 'package:family_core/family_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

enum SideFilter { everyone, father, mother }

class TreeViewState {
  const TreeViewState({this.focusId, this.side = SideFilter.everyone, this.collapsed = const {}});

  /// Null means “me”.
  final String? focusId;
  final SideFilter side;
  final Set<String> collapsed;

  TreeViewState copyWith({String? Function()? focusId, SideFilter? side, Set<String>? collapsed}) => TreeViewState(
        focusId: focusId != null ? focusId() : this.focusId,
        side: side ?? this.side,
        collapsed: collapsed ?? this.collapsed,
      );
}

class TreeViewController extends Notifier<TreeViewState> {
  @override
  TreeViewState build() => const TreeViewState();

  void focusOn(String? personId) => state = state.copyWith(focusId: () => personId, collapsed: const {});
  void setSide(SideFilter s) => state = state.copyWith(side: s);

  void toggleCollapsed(String personId) {
    final next = {...state.collapsed};
    if (!next.remove(personId)) next.add(personId);
    state = state.copyWith(collapsed: next);
  }
}

final treeViewProvider = NotifierProvider<TreeViewController, TreeViewState>(TreeViewController.new);

class TreeModel {
  const TreeModel({required this.layout, required this.kinship, required this.focusId, required this.config});
  final TreeLayout layout;
  final Kinship kinship;
  final String focusId;
  final LayoutConfig config;
}

const treeConfig = LayoutConfig();

final treeModelProvider = Provider<AsyncValue<TreeModel?>>((ref) {
  final kin = ref.watch(kinshipProvider);
  final view = ref.watch(treeViewProvider);
  return kin.whenData((k) {
    final me = k.viewerId;
    if (me == null) return null;
    final focus = view.focusId != null && k.graph[view.focusId!]?.status == PersonStatus.active ? view.focusId! : me;
    bool Function(String)? include;
    if (view.side != SideFilter.everyone) {
      final drop = view.side == SideFilter.father ? FamilySide.mother : FamilySide.father;
      include = (id) => k.side(id) != drop;
    }
    final layout = TreeLayoutEngine(k.graph, config: treeConfig).layout(focus, collapsed: view.collapsed, include: include);
    return TreeModel(layout: layout, kinship: k, focusId: focus, config: treeConfig);
  });
});
