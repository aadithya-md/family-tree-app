import 'dart:async';
import 'dart:typed_data';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

import 'remote_store.dart';

/// Web client ID from the Google Cloud project that also holds the Android (and later Apple)
/// OAuth clients; all of them must share one project, because the hidden folder is per project.
/// A client ID is a public identifier, not a secret; override with --dart-define=GOOGLE_SERVER_CLIENT_ID=….
const googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '620125153531-mlcv61qmqo7fjekn39ngulilfbgkbbrb.apps.googleusercontent.com',
);

bool get driveConfigured => googleServerClientId.isNotEmpty;

/// Sign-in asks only for drive.appdata: a hidden folder this app can see, and nothing else in Drive.
class DriveAuth {
  static const scopes = [drive.DriveApi.driveAppdataScope];
  static bool _initialized = false;

  GoogleSignIn get _gsi => GoogleSignIn.instance;

  Future<void> _init() async {
    if (_initialized) return;
    await _gsi.initialize(serverClientId: googleServerClientId);
    _initialized = true;
  }

  /// The account already signed in on this device, without showing anything.
  Future<GoogleSignInAccount?> silent() async {
    await _init();
    return _gsi.attemptLightweightAuthentication();
  }

  Future<GoogleSignInAccount> signIn() async {
    await _init();
    return _gsi.authenticate(scopeHint: scopes);
  }

  /// Drive access for [account]; asks for the permission only when [prompt] is true.
  Future<drive.DriveApi?> api(GoogleSignInAccount account, {bool prompt = false}) async {
    var auth = await account.authorizationClient.authorizationForScopes(scopes);
    if (auth == null && prompt) auth = await account.authorizationClient.authorizeScopes(scopes);
    if (auth == null) return null;
    return drive.DriveApi(auth.authClient(scopes: scopes));
  }

  Future<void> signOut() async {
    await _init();
    await _gsi.disconnect();
  }
}

class DriveRemoteStore implements RemoteStore {
  DriveRemoteStore(this.api);

  final drive.DriveApi api;
  Map<String, String>? _ids;

  Future<Map<String, String>> _index({bool refresh = false}) async {
    if (_ids != null && !refresh) return _ids!;
    final ids = <String, String>{};
    String? page;
    do {
      final res = await _guard(
        () => api.files.list(spaces: 'appDataFolder', pageSize: 1000, pageToken: page, $fields: 'nextPageToken, files(id, name)'),
      );
      for (final f in res.files ?? const <drive.File>[]) {
        ids[f.name!] = f.id!;
      }
      page = res.nextPageToken;
    } while (page != null);
    return _ids = ids;
  }

  @override
  Future<List<String>> list(String prefix) async => (await _index(refresh: true)).keys.where((n) => n.startsWith(prefix)).toList()..sort();

  @override
  Future<Uint8List?> read(String name) async {
    final id = (await _index())[name];
    if (id == null) return null;
    final media = await _guard(() => api.files.get(id, downloadOptions: drive.DownloadOptions.fullMedia)) as drive.Media;
    final out = BytesBuilder(copy: false);
    await for (final chunk in media.stream) {
      out.add(chunk);
    }
    return out.takeBytes();
  }

  @override
  Future<void> write(String name, Uint8List bytes) async {
    final ids = await _index();
    final media = drive.Media(Stream.value(bytes), bytes.length);
    final options = bytes.length > 5 * 1024 * 1024 ? drive.ResumableUploadOptions() : drive.UploadOptions.defaultOptions;
    final id = ids[name];
    if (id != null) {
      await _guard(() => api.files.update(drive.File(), id, uploadMedia: media, uploadOptions: options));
    } else {
      final created = await _guard(
        () => api.files.create(
          drive.File(name: name, parents: ['appDataFolder']),
          uploadMedia: media,
          uploadOptions: options,
        ),
      );
      ids[name] = created.id!;
    }
  }

  @override
  Future<void> delete(String name) async {
    final ids = await _index();
    final id = ids.remove(name);
    if (id != null) await _guard(() => api.files.delete(id));
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on drive.DetailedApiRequestError catch (e) {
      final reason = e.errors.map((x) => x.reason).join(',');
      if (e.status == 403 && reason.contains('storageQuotaExceeded')) {
        throw RemoteStoreException(RemoteError.quotaFull, 'Your Google Drive is full.');
      }
      if (e.status == 401 || e.status == 403) {
        throw RemoteStoreException(RemoteError.signedOut, 'Google Drive access was removed. Reconnect to keep backing up.');
      }
      throw RemoteStoreException(RemoteError.other, e.message ?? 'Google Drive error ${e.status}');
    } on TimeoutException {
      throw RemoteStoreException(RemoteError.network, 'No connection to Google Drive.');
    } on Exception catch (e) {
      if ('$e'.contains('SocketException') || '$e'.contains('ClientException')) {
        throw RemoteStoreException(RemoteError.network, 'No connection to Google Drive.');
      }
      rethrow;
    }
  }
}
