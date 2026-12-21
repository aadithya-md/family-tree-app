import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/about_you_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/people/people_screen.dart';
import '../features/person/delete_screen.dart';
import '../features/person/edit_screen.dart';
import '../features/person/person_screen.dart';
import '../features/person/relationships_screen.dart';
import '../features/photos/gallery_screen.dart';
import '../features/photos/photo_screen.dart';
import '../features/photos/tag_faces_screen.dart';
import '../features/relate/relate_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/share/share_screen.dart';
import '../features/tree/tree_controller.dart';
import '../features/tree/tree_screen.dart';
import '../ui/theme.dart';
import 'providers.dart';
import '../features/settings/backup_screen.dart';
import '../features/people/who_am_i_screen.dart';

/// Re-runs redirects when “me” appears or disappears.
class _MeListenable extends ChangeNotifier {
  _MeListenable(Ref ref) {
    ref.listen(meIdProvider, (_, next) {
      value = next;
      notifyListeners();
    }, fireImmediately: true);
  }
  AsyncValue<String?> value = const AsyncLoading();
}

final routerProvider = Provider<GoRouter>((ref) {
  final me = _MeListenable(ref);
  return GoRouter(
    initialLocation: '/tree',
    refreshListenable: me,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (me.value.isLoading) return loc == '/loading' ? null : '/loading';
      final hasMe = me.value.value != null;
      final onboarding = loc.startsWith('/welcome');
      if (!hasMe && !onboarding) return '/welcome';
      if (hasMe && (onboarding || loc == '/loading')) return '/tree';
      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (_, _) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: '/welcome',
        builder: (_, _) => _page(const WelcomeScreen()),
        routes: [GoRoute(path: 'you', builder: (_, _) => _page(const AboutYouScreen()))],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/tree', builder: (_, _) => const TreeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/photos', builder: (_, _) => const GalleryScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/people', builder: (_, _) => const PeopleScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/person/:id',
        builder: (_, s) => _page(PersonScreen(personId: s.pathParameters['id']!)),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, s) => _page(EditPersonScreen(personId: s.pathParameters['id']!)),
          ),
          GoRoute(
            path: 'relationships',
            builder: (_, s) => _page(RelationshipsScreen(personId: s.pathParameters['id']!)),
          ),
          GoRoute(
            path: 'delete',
            builder: (_, s) => _page(DeletePersonScreen(personId: s.pathParameters['id']!)),
          ),
        ],
      ),
      GoRoute(
        path: '/relate',
        builder: (_, s) => _page(
          RelateScreen(
            anchorId: s.uri.queryParameters['anchor']!,
            preset: s.uri.queryParameters['kind'],
            existingId: s.uri.queryParameters['existing'],
            becomeMe: s.uri.queryParameters['becomeMe'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: '/photo/:id',
        builder: (_, s) => _page(PhotoScreen(photoId: s.pathParameters['id']!, tagFor: s.uri.queryParameters['tagFor'])),
      ),
      GoRoute(
        path: '/album/:id',
        builder: (_, s) => _page(AlbumScreen(albumId: s.pathParameters['id']!)),
      ),
      GoRoute(path: '/tag', builder: (_, _) => _page(const TagFacesScreen())),
      GoRoute(path: '/share', builder: (_, _) => _page(const ShareScreen())),
      GoRoute(path: '/archived', builder: (_, _) => _page(const ArchivedPeopleScreen())),
      GoRoute(path: '/who-am-i', builder: (_, _) => _page(const WhoAmIScreen())),
      GoRoute(path: '/backup', builder: (_, _) => _page(const BackupScreen())),
    ],
  );
});

/// Targeting Android 16 draws the app edge to edge; pushed screens keep their content above the
/// system navigation bar, with the page colour showing behind it.
Widget _page(Widget child) => ColoredBox(
  color: Palette.ground,
  child: SafeArea(top: false, left: false, right: false, child: child),
);

class _Shell extends ConsumerWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  /// Back returns to the Tree tab, then retraces earlier centres, then leaves the app. It's handled
  /// here because Android only asks the outermost screen whether the app wants the gesture.
  @override
  Widget build(BuildContext context, WidgetRef ref) => PopScope(
    canPop: shell.currentIndex == 0 && ref.watch(treeViewProvider.select((v) => v.history.isEmpty)),
    onPopInvokedWithResult: (popped, _) {
      if (popped) return;
      shell.currentIndex == 0 ? ref.read(treeViewProvider.notifier).back() : shell.goBranch(0);
    },
    child: Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.account_tree_outlined), selectedIcon: Icon(Icons.account_tree), label: 'Tree'),
          NavigationDestination(icon: Icon(Icons.photo_library_outlined), selectedIcon: Icon(Icons.photo_library), label: 'Photos'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'People'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    ),
  );
}
