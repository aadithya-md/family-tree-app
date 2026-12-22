import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart' show AccessDeniedException;

import 'remote_store.dart';

/// Web client ID from the Google Cloud project that also holds the Android (and later Apple)
/// OAuth clients; all of them must share one project, because the hidden folder is per project.
/// A client ID is a public identifier, not a secret; override with --dart-define=GOOGLE_SERVER_CLIENT_ID=….
const googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '620125153531-mlcv61qmqo7fjekn39ngulilfbgkbbrb.apps.googleusercontent.com',
);

/// The iOS client ID from the same project, used on iPhone, iPad and Mac. Google's sign-in on
/// Apple devices stops the app if it is missing, so Drive stays off there until it is set.
const googleAppleClientId = String.fromEnvironment(
  'GOOGLE_APPLE_CLIENT_ID',
  defaultValue: '620125153531-s3tk1j40pg3b8jranrsu0ap4dnslrq5f.apps.googleusercontent.com',
);

bool get driveConfigured => googleServerClientId.isNotEmpty && (!(Platform.isIOS || Platform.isMacOS) || googleAppleClientId.isNotEmpty);

/// Sign-in asks only for drive.appdata: a hidden folder this app can see, and nothing else in Drive.
class DriveAuth {
  static const scopes = [drive.DriveApi.driveAppdataScope];
  static bool _initialized = false;

  GoogleSignIn get _gsi => GoogleSignIn.instance;

  Future<void> _init() async {
    if (_initialized) return;
    await _gsi.initialize(clientId: Platform.isIOS || Platform.isMacOS ? googleAppleClientId : null, serverClientId: googleServerClientId);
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

  String? _token;

  /// Drive access for [account]; asks for the permission only when [prompt] is true. Google keeps
  /// handing out the same access token after it expires (about an hour), so [renew] discards it
  /// first and a fresh one comes back.
  Future<drive.DriveApi?> api(GoogleSignInAccount account, {bool prompt = false, bool renew = false}) async {
    if (renew && _token != null) {
      await account.authorizationClient.clearAuthorizationToken(accessToken: _token!);
      _token = null;
    }
    var auth = await account.authorizationClient.authorizationForScopes(scopes);
    if (auth == null && prompt) auth = await account.authorizationClient.authorizeScopes(scopes);
    if (auth == null) return null;
    _token = auth.accessToken;
    return drive.DriveApi(auth.authClient(scopes: scopes));
  }

  Future<void> signOut() async {
    await _init();
    await _gsi.disconnect();
  }
}

class DriveRemoteStore implements RemoteStore {
  /// [connect] gives Drive access; with renew, a new access token in place of the current one, or
  /// null when access was taken away.
  DriveRemoteStore(this.connect);

  final Future<drive.DriveApi?> Function({bool renew}) connect;
  drive.DriveApi? _api;
  DateTime _since = DateTime(0);

  static const _tokenLife = Duration(minutes: 45);
  Map<String, String>? _ids;

  Future<Map<String, String>> _index({bool refresh = false}) async {
    if (_ids != null && !refresh) return _ids!;
    final ids = <String, String>{};
    String? page;
    do {
      final res = await _guard(
        (api) => api.files.list(spaces: 'appDataFolder', pageSize: 1000, pageToken: page, $fields: 'nextPageToken, files(id, name)'),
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
    final media = await _guard((api) => api.files.get(id, downloadOptions: drive.DownloadOptions.fullMedia)) as drive.Media;
    final out = BytesBuilder(copy: false);
    await for (final chunk in media.stream) {
      out.add(chunk);
    }
    return out.takeBytes();
  }

  @override
  Future<void> write(String name, Uint8List bytes) async {
    final ids = await _index();
    // A retry needs its own copy of the upload stream.
    drive.Media media() => drive.Media(Stream.value(bytes), bytes.length);
    final options = bytes.length > 5 * 1024 * 1024 ? drive.ResumableUploadOptions() : drive.UploadOptions.defaultOptions;
    final id = ids[name];
    if (id != null) {
      await _guard((api) => api.files.update(drive.File(), id, uploadMedia: media(), uploadOptions: options));
    } else {
      final created = await _guard(
        (api) => api.files.create(
          drive.File(name: name, parents: ['appDataFolder']),
          uploadMedia: media(),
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
    if (id != null) await _guard((api) => api.files.delete(id));
  }

  Future<drive.DriveApi> _access({required bool renew}) async {
    final api = await connect(renew: renew);
    if (api == null) throw RemoteStoreException(RemoteError.signedOut, 'Google Drive access was removed. Reconnect to keep backing up.');
    _since = DateTime.now();
    return _api = api;
  }

  /// Runs [call], renewing the access token before it expires, and once more if Google turns it down.
  Future<T> _guard<T>(Future<T> Function(drive.DriveApi api) call) async {
    final stale = _api == null || DateTime.now().difference(_since) > _tokenLife;
    final api = stale ? await _access(renew: _api != null) : _api!;
    try {
      return await _translate(() => call(api));
    } on RemoteStoreException catch (e) {
      if (e.kind != RemoteError.signedOut) rethrow;
      return _translate(() async => call(await _access(renew: true)));
    }
  }

  Future<T> _translate<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AccessDeniedException {
      throw RemoteStoreException(RemoteError.signedOut, 'Google Drive access was removed. Reconnect to keep backing up.');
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
      if (e is RemoteStoreException) rethrow;
      throw RemoteStoreException(RemoteError.other, 'Google Drive didn’t respond as expected. It will try again later.');
    }
  }
}
