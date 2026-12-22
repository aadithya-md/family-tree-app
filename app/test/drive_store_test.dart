import 'dart:convert';
import 'dart:typed_data';

import 'package:family_tree/sync/drive_store.dart';
import 'package:family_tree/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Drive as seen with one access token: [valid] decides whether Google still accepts it.
drive.DriveApi _drive(String token, bool Function(String) valid, List<String> uploads) {
  final inner = MockClient((req) async {
    if (!valid(token)) return http.Response('', 401, headers: {'www-authenticate': 'Bearer error="invalid_token"'});
    if (req.method == 'GET') return http.Response(jsonEncode({'files': []}), 200, headers: {'content-type': 'application/json'});
    uploads.add(token);
    return http.Response(jsonEncode({'id': 'f1'}), 200, headers: {'content-type': 'application/json'});
  });
  final creds = AccessCredentials(AccessToken('Bearer', token, DateTime.now().toUtc().add(const Duration(hours: 1))), null, const []);
  return drive.DriveApi(authenticatedClient(inner, creds));
}

void main() {
  test('an expired access token is renewed once and the upload goes through', () async {
    var issued = 0;
    final uploads = <String>[];
    final renewals = <bool>[];
    final store = DriveRemoteStore(({bool renew = false}) async {
      renewals.add(renew);
      // The first token Google hands out has already expired.
      return _drive('t${issued++}', (t) => t != 't0', uploads);
    });
    await store.write('snapshot.json.gz', Uint8List.fromList([1, 2, 3]));
    expect(uploads, ['t1']);
    expect(renewals, [false, true]);
  });

  test('when access was really taken away, the message says to reconnect', () async {
    final store = DriveRemoteStore(({bool renew = false}) async => renew ? null : _drive('t', (_) => false, []));
    await expectLater(
      store.list('changes/'),
      throwsA(
        isA<RemoteStoreException>()
            .having((e) => e.kind, 'kind', RemoteError.signedOut)
            .having((e) => e.message, 'message', contains('Reconnect')),
      ),
    );
  });
}
