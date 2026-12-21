import 'package:family_core/family_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/change_recorder.dart';
import '../data/database.dart';
import '../data/family_repository.dart';
import '../data/photo_repository.dart';
import '../data/tree_file.dart';
import '../platform/face_detector.dart';
import '../platform/photo_storage.dart';

/// Overridden in main() once storage is open.
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());
final changeRecorderProvider = Provider<ChangeRecorder>((ref) => throw UnimplementedError());
final photoStorageProvider = Provider<PhotoStorage>((ref) => throw UnimplementedError());
final preferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());
final faceDetectorProvider = Provider<FaceDetector>((ref) {
  final d = createFaceDetector();
  ref.onDispose(d.close);
  return d;
});

final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => FamilyRepository(ref.watch(databaseProvider), ref.watch(changeRecorderProvider)),
);

final photoRepositoryProvider = Provider<PhotoRepository>(
  (ref) => PhotoRepository(
    ref.watch(databaseProvider),
    ref.watch(changeRecorderProvider),
    ref.watch(photoStorageProvider),
    ref.watch(faceDetectorProvider),
    ref.watch(familyRepositoryProvider),
  ),
);

/// Runs once per launch.
final faceCleanupProvider = FutureProvider<int>((ref) => ref.watch(photoRepositoryProvider).removeDuplicateFaces());

final treeFileServiceProvider = Provider<TreeFileService>(
  (ref) => TreeFileService(ref.watch(databaseProvider), ref.watch(photoStorageProvider)),
);

final graphProvider = StreamProvider<FamilyGraph>((ref) => ref.watch(familyRepositoryProvider).watchGraph());

final meIdProvider = StreamProvider<String?>((ref) => ref.watch(familyRepositoryProvider).watchMeId());

final friendsProvider = StreamProvider<List<FriendLink>>((ref) => ref.watch(familyRepositoryProvider).watchFriends());

final deletedPeopleProvider = StreamProvider<List<Person>>((ref) => ref.watch(familyRepositoryProvider).watchDeleted());

// ---- Settings ----------------------------------------------------------------------------------

enum RelationLanguage { english, malayalam }

class AppSettings {
  const AppSettings({this.language = RelationLanguage.english, this.malayalamScript = true});

  final RelationLanguage language;

  /// Show Malayalam in Malayalam script first, with the Latin spelling underneath.
  final bool malayalamScript;

  AppSettings copyWith({RelationLanguage? language, bool? malayalamScript}) =>
      AppSettings(language: language ?? this.language, malayalamScript: malayalamScript ?? this.malayalamScript);
}

class SettingsController extends Notifier<AppSettings> {
  late SharedPreferences _prefs;

  @override
  AppSettings build() {
    _prefs = ref.watch(preferencesProvider);
    return AppSettings(
      language: RelationLanguage.values.byName(_prefs.getString('relation_language') ?? RelationLanguage.english.name),
      malayalamScript: _prefs.getBool('malayalam_script') ?? true,
    );
  }

  void setLanguage(RelationLanguage l) {
    _prefs.setString('relation_language', l.name);
    state = state.copyWith(language: l);
  }

  void setMalayalamScript(bool v) {
    _prefs.setBool('malayalam_script', v);
    state = state.copyWith(malayalamScript: v);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final overridesProvider = StreamProvider<Map<String, String>>((ref) {
  final lang = ref.watch(settingsProvider.select((s) => s.language));
  return ref.watch(familyRepositoryProvider).watchOverrides(lang == RelationLanguage.malayalam ? 'ml' : 'en');
});

// ---- Derived relations -------------------------------------------------------------------------

class RelationLabel {
  const RelationLabel(this.text, {this.sub, this.needsAgeHint = false});
  final String text;

  /// The Latin spelling under Malayalam script, or the English meaning.
  final String? sub;
  final bool needsAgeHint;
}

/// Derived relations from one viewer. Labels, sides and generations are never stored.
class Kinship {
  Kinship({
    required this.graph,
    required this.viewerId,
    required this.relations,
    required this.settings,
    required this.overrides,
    this.friends = const [],
  });

  final FamilyGraph graph;
  final String? viewerId;
  final Map<String, Relation> relations;
  final AppSettings settings;
  final Map<String, String> overrides;
  final List<FriendLink> friends;

  List<String> friendsOf(String id) => [
    for (final f in friends)
      if (f.involves(id)) f.other(id),
  ];

  static const _en = EnglishNamer();
  static final _ml = MalayalamNamer();
  final _cache = <String, RelationLabel?>{};

  FamilySide side(String id) => relations[id]?.side ?? FamilySide.none;

  RelationLabel? label(String id) => _cache.putIfAbsent(id, () => _label(id));

  RelationLabel? _label(String id) {
    final r = relations[id];
    if (r == null) return _friendLabel(id);
    if (r.isSelf) return const RelationLabel('You');
    final english = capitalize(_en.name(r));
    final override = overrides[id];
    if (settings.language == RelationLanguage.english) {
      return RelationLabel(override ?? english);
    }
    if (override != null) return RelationLabel(override, sub: english);
    final ml = _ml.name(r);
    return settings.malayalamScript
        ? RelationLabel(ml.term.script, sub: ml.term.latin, needsAgeHint: ml.needsAgeHint)
        : RelationLabel(ml.term.latin, sub: english, needsAgeHint: ml.needsAgeHint);
  }

  /// Friends sit outside the family graph: “Friend” for mine, “Ravi’s friend” for someone else's.
  RelationLabel? _friendLabel(String id) {
    final of = friendsOf(id);
    if (of.isEmpty) return null;
    final ml = settings.language == RelationLanguage.malayalam;
    if (of.contains(viewerId)) {
      if (!ml) return const RelationLabel('Friend');
      return settings.malayalamScript ? const RelationLabel('സുഹൃത്ത്', sub: 'Suhruthu') : const RelationLabel('Suhruthu', sub: 'Friend');
    }
    final through = of.firstWhere((o) => relations.containsKey(o), orElse: () => of.first);
    final name = graph[through]?.displayName ?? '';
    if (!ml) return RelationLabel('$name’s friend');
    return settings.malayalamScript ? RelationLabel('$nameന്റെ സുഹൃത്ത്', sub: '$name’s friend') : RelationLabel('$name’s friend');
  }

  /// One-line label for small spaces such as tree nodes.
  String shortLabel(String id) => label(id)?.text ?? '';

  String englishLabel(String id) {
    final r = relations[id];
    if (r == null) return '';
    return capitalize(_en.name(r));
  }
}

final kinshipProvider = Provider<AsyncValue<Kinship>>((ref) {
  final graph = ref.watch(graphProvider);
  final me = ref.watch(meIdProvider);
  final settings = ref.watch(settingsProvider);
  final overrides = ref.watch(overridesProvider).value ?? const {};
  final friends = ref.watch(friendsProvider).value ?? const <FriendLink>[];
  return graph.whenData((g) {
    final viewer = me.value;
    final relations = viewer == null ? const <String, Relation>{} : KinshipEngine(g).relationsFrom(viewer);
    return Kinship(graph: g, viewerId: viewer, relations: relations, settings: settings, overrides: overrides, friends: friends);
  });
});
