import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import 'tree_controller.dart';
import 'tree_painter.dart';
import '../../sync/sync_controller.dart';

class TreeScreen extends ConsumerStatefulWidget {
  const TreeScreen({super.key});

  @override
  ConsumerState<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends ConsumerState<TreeScreen> with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  Animation<Matrix4>? _tween;
  Size _viewportSize = Size.zero;
  String? _centredFor;
  Offset? _lastOrigin;
  TreeModel? _lastModel;
  final _avatars = <String, ui.Image>{};
  final _loading = <String>{};

  static const _margin = 240.0;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() {
      if (_tween != null) _transform.value = _tween!.value;
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    _transform.dispose();
    super.dispose();
  }

  Offset _origin(TreeModel m) {
    final b = m.layout.bounds(m.config);
    return Offset(-b.left + _margin, -b.top + _margin + 40);
  }

  Size _canvasSize(TreeModel m) {
    final b = m.layout.bounds(m.config);
    return Size(b.right - b.left + _margin * 2, b.bottom - b.top + _margin * 2 + 40);
  }

  /// Someone with no children sits lower, which leaves room for their grandparents.
  double _anchorY(TreeModel m, String personId) => m.kinship.graph.childrenOf(personId).any((c) => m.layout.node(c) != null) ? 0.4 : 0.62;

  /// Moves to a newly centred person, starting from where they already were on screen.
  void _recentre(TreeModel m, Offset? from) {
    if (from != null && (Offset.zero & _viewportSize).contains(from)) {
      final s = _transform.value.getMaxScaleOnAxis();
      final p = _origin(m);
      _transform.value = Matrix4.identity()
        ..translateByDouble(from.dx - p.dx * s, from.dy - p.dy * s, 0, 1)
        ..scaleByDouble(s, s, 1, 1);
      _centreOn(m, m.focusId, scale: 1);
    } else {
      _centreOn(m, m.focusId, animate: false, scale: 1);
    }
  }

  void _centreOn(TreeModel m, String personId, {bool animate = true, double? scale}) {
    final node = m.layout.node(personId);
    if (node == null || _viewportSize == Size.zero) return;
    final s = scale ?? _transform.value.getMaxScaleOnAxis().clamp(0.6, 1.4);
    final p = _origin(m) + Offset(node.x, node.y);
    final target = Matrix4.identity()
      ..translateByDouble(_viewportSize.width / 2 - p.dx * s, _viewportSize.height * _anchorY(m, personId) - p.dy * s, 0, 1)
      ..scaleByDouble(s, s, 1, 1);
    if (!animate) {
      _transform.value = target;
      return;
    }
    _tween = Matrix4Tween(begin: _transform.value, end: target).animate(CurvedAnimation(parent: _anim, curve: Curves.easeInOutCubic));
    _anim.forward(from: 0);
  }

  void _zoom(double factor) {
    final s = _transform.value.getMaxScaleOnAxis();
    final next = (s * factor).clamp(0.2, 2.5);
    final c = Offset(_viewportSize.width / 2, _viewportSize.height / 2);
    final scene = _transform.toScene(c);
    final target = Matrix4.identity()
      ..translateByDouble(c.dx - scene.dx * next, c.dy - scene.dy * next, 0, 1)
      ..scaleByDouble(next, next, 1, 1);
    _tween = Matrix4Tween(begin: _transform.value, end: target).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _anim.forward(from: 0);
  }

  void _loadAvatars(Kinship k) {
    final storage = ref.read(photoStorageProvider);
    for (final p in k.graph.visiblePeople) {
      final f = p.profileFaceId;
      if (f == null || _avatars.containsKey(f) || !_loading.add(f)) continue;
      final file = File(storage.avatarPath(f));
      file.exists().then((ok) async {
        if (!ok) return;
        final codec = await ui.instantiateImageCodec(await file.readAsBytes());
        final img = (await codec.getNextFrame()).image;
        if (mounted) setState(() => _avatars[f] = img);
      });
    }
  }

  void _onTap(TreeModel m, NodeIndex index, Offset local) {
    for (final t in OtherFamilyTab.all(m.layout, m.kinship.graph, m.config, index.origin)) {
      if (t.rect.inflate(8).contains(local)) {
        ref.read(treeViewProvider.notifier).focusOn(t.node.personId == m.kinship.viewerId ? null : t.node.personId);
        return;
      }
    }
    final n = index.hit(local);
    if (n == null) return;
    final view = ref.read(treeViewProvider);
    if (view.collapsed.contains(n.personId)) {
      ref.read(treeViewProvider.notifier).toggleCollapsed(n.personId);
      return;
    }
    context.push('/person/${n.personId}');
  }

  void _onLongPress(TreeModel m, NodeIndex index, Offset local) {
    final n = index.hit(local);
    if (n == null) return;
    if (m.kinship.graph.childrenOf(n.personId).isEmpty && n.hiddenCount == 0) return;
    ref.read(treeViewProvider.notifier).toggleCollapsed(n.personId);
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(treeModelProvider);
    final view = ref.watch(treeViewProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: model.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (m) {
            if (m == null) return const SizedBox.shrink();
            final visible = m.kinship.graph.visiblePeople.length;
            if (visible <= 1) return _EmptyTree(meId: m.kinship.viewerId!);
            _loadAvatars(m.kinship);
            return _buildTree(context, m, view);
          },
        ),
      ),
    );
  }

  Widget _buildTree(BuildContext context, TreeModel m, TreeViewState view) {
    final origin = _origin(m);
    final size = _canvasSize(m);
    final index = NodeIndex(m.layout.nodes, m.config, origin);
    final gens = m.layout.nodes.map((n) => n.generation).toSet().length;
    final count = m.kinship.graph.visiblePeople.length;
    final focusPerson = m.kinship.graph[m.focusId];
    final isMeFocus = m.focusId == m.kinship.viewerId;

    final key = '${m.focusId}|${view.side}';
    if (_centredFor != key) {
      _centredFor = key;
      final before = _lastModel?.layout.node(m.focusId);
      final from = before == null ? null : MatrixUtils.transformPoint(_transform.value, _lastOrigin! + Offset(before.x, before.y));
      WidgetsBinding.instance.addPostFrameCallback((_) => _recentre(m, from));
    } else if (_lastOrigin != null && _lastOrigin != origin) {
      // The canvas grew on the left or top; shift the view so people already on screen stay put.
      final delta = origin - _lastOrigin!;
      if (_anim.isAnimating) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _centreOn(m, m.focusId, scale: 1));
      } else {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _transform.value = _transform.value.clone()..translateByDouble(-delta.dx, -delta.dy, 0, 1),
        );
      }
    }
    _lastOrigin = origin;
    _lastModel = m;

    return Column(
      children: [
        Container(
          color: Palette.ground,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMeFocus ? 'Our family' : '${focusPerson?.displayName ?? ''}’s family',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(
                          '$gens generations · ${m.layout.nodes.length < count ? '${m.layout.nodes.length} of ' : ''}$count people',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  _RoundIcon(icon: Icons.search, label: 'Search people', onTap: () => context.go('/people')),
                  const SizedBox(width: 8),
                  _RoundIcon(icon: Icons.ios_share, label: 'Share tree', onTap: () => context.push('/share')),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (!isMeFocus)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(Icons.my_location, size: 16, color: Palette.green),
                          label: const Text('Back to me'),
                          onPressed: () => ref.read(treeViewProvider.notifier).focusOn(null),
                        ),
                      ),
                    for (final (f, label) in [
                      (SideFilter.everyone, 'Everyone'),
                      (SideFilter.father, isMeFocus ? 'Father’s side' : '${focusPerson?.displayName}’s father’s side'),
                      (SideFilter.mother, isMeFocus ? 'Mother’s side' : '${focusPerson?.displayName}’s mother’s side'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: view.side == f,
                          onSelected: (_) => ref.read(treeViewProvider.notifier).setSide(f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _Legend(mine: isMeFocus),
              const _BackupBanner(),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _DotsPainter())),
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final first = _viewportSize == Size.zero;
                    _viewportSize = c.biggest;
                    if (first) WidgetsBinding.instance.addPostFrameCallback((_) => _centreOn(m, m.focusId, animate: false, scale: 1));
                    return InteractiveViewer(
                      transformationController: _transform,
                      constrained: false,
                      minScale: 0.2,
                      maxScale: 2.5,
                      boundaryMargin: const EdgeInsets.all(400),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) => _onTap(m, index, d.localPosition),
                        onLongPressStart: (d) => _onLongPress(m, index, d.localPosition),
                        child: ValueListenableBuilder<Matrix4>(
                          valueListenable: _transform,
                          builder: (context, matrix, _) {
                            final s = matrix.getMaxScaleOnAxis();
                            final topLeft = _transform.toScene(Offset.zero);
                            final viewport = topLeft & Size(_viewportSize.width / s, _viewportSize.height / s);
                            return CustomPaint(
                              size: size,
                              painter: TreePainter(
                                layout: m.layout,
                                kinship: m.kinship,
                                config: m.config,
                                origin: origin,
                                viewport: viewport,
                                scale: s,
                                avatars: Map.of(_avatars),
                                meId: m.kinship.viewerId,
                                sideOf: m.side,
                                repaint: _transform,
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                left: 20,
                bottom: 20,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Palette.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Palette.border),
                  ),
                  child: Row(
                    children: [
                      IconButton(tooltip: 'Zoom out', onPressed: () => _zoom(1 / 1.3), icon: const Icon(Icons.remove)),
                      IconButton(tooltip: 'Zoom in', onPressed: () => _zoom(1.3), icon: const Icon(Icons.add)),
                      IconButton(
                        tooltip: 'Centre on me',
                        style: IconButton.styleFrom(backgroundColor: Palette.greenTint, foregroundColor: Palette.green),
                        onPressed: () {
                          if (!isMeFocus) {
                            ref.read(treeViewProvider.notifier).focusOn(null);
                          } else {
                            _centreOn(m, m.focusId, scale: 1);
                          }
                        },
                        icon: const Icon(Icons.my_location),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 20,
                bottom: 20,
                child: FloatingActionButton.extended(
                  heroTag: 'add-member',
                  backgroundColor: Palette.green,
                  foregroundColor: Colors.white,
                  onPressed: () => context.push('/relate?anchor=${m.focusId}'),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Add member', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shown when the tree has never been backed up to Drive, or not for more than a week.
class _BackupBanner extends ConsumerWidget {
  const _BackupBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(syncProvider);
    if (s.phase == SyncPhase.unavailable || s.phase == SyncPhase.syncing || !s.stale && s.phase != SyncPhase.failed) {
      return const SizedBox.shrink();
    }
    final text = switch (s.phase) {
      SyncPhase.failed => 'Backup didn’t finish · Check',
      _ when s.lastSync == null => 'Not backed up yet · Set up Google Drive',
      _ => 'Last backed up ${DateTime.now().difference(s.lastSync!).inDays} days ago · Back up',
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: () => context.push('/backup'),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, size: 16, color: s.phase == SyncPhase.failed ? Palette.danger : Palette.inkSoft),
            const SizedBox(width: 6),
            Text(text, style: TextStyle(fontSize: 12.5, color: s.phase == SyncPhase.failed ? Palette.danger : Palette.inkSoft)),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: Palette.surface,
      side: const BorderSide(color: Palette.border),
      fixedSize: const Size(44, 44),
    ),
    icon: Icon(icon, color: Palette.ink, size: 20),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.mine});

  /// The colours follow the person named in the heading.
  final bool mine;

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, String label) => Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: Palette.inkMid)),
        ],
      ),
    );
    return Wrap(
      children: [
        dot(Palette.fatherDot, 'Father’s'),
        dot(Palette.motherDot, 'Mother’s'),
        dot(Palette.ownDot, mine ? 'Yours' : 'Own'),
        dot(Palette.deceasedDot, 'Passed away'),
      ],
    );
  }
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Palette.dots;
    for (var x = 8.0; x < size.width; x += 16) {
      for (var y = 8.0; y < size.height; y += 16) {
        canvas.drawCircle(Offset(x, y), 1, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => false;
}

/// First run: just me, with placeholders for the five closest relatives.
class _EmptyTree extends ConsumerWidget {
  const _EmptyTree({required this.meId});
  final String meId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(graphProvider).value?[meId];
    if (me == null) return const SizedBox.shrink();
    Widget slot(String label, String kind) => Semantics(
      button: true,
      label: 'Add $label',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push('/relate?anchor=$meId&kind=$kind'),
        child: SizedBox(
          width: 84,
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Palette.inkFaint, width: 2, style: BorderStyle.solid),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.add, color: Palette.inkSoft),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Palette.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _DotsPainter())),
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('Your family', style: Theme.of(context).textTheme.headlineMedium),
            Text('Just you so far', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Next: add your parents', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    const Text('Everyone else is worked out from these direct links.', style: TextStyle(color: Palette.inkSoft)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [slot('Father', 'father'), const SizedBox(width: 24), slot('Mother', 'mother')],
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                slot('Sibling', 'sibling'),
                Column(
                  children: [
                    PersonAvatar(person: me, size: 64, isMe: true),
                    const SizedBox(height: 4),
                    Text(me.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Text(
                      'You',
                      style: TextStyle(fontSize: 12, color: Palette.green, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                slot('Partner', 'spouse'),
              ],
            ),
            const SizedBox(height: 28),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [slot('Child', 'child')]),
            const SizedBox(height: 40),
            FilledButton(onPressed: () => context.push('/relate?anchor=$meId&kind=father'), child: const Text('Add your parents')),
          ],
        ),
      ],
    );
  }
}
