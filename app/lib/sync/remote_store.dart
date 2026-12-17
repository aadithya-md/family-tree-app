import 'dart:typed_data';

/// The hidden app folder in Drive, seen as flat file names such as `changes/<device>/<seq>.json.gz`.
abstract interface class RemoteStore {
  Future<List<String>> list(String prefix);
  Future<Uint8List?> read(String name);
  Future<void> write(String name, Uint8List bytes);
  Future<void> delete(String name);
}

class RemoteStoreException implements Exception {
  RemoteStoreException(this.kind, this.message);
  final RemoteError kind;
  final String message;

  @override
  String toString() => message;
}

enum RemoteError { quotaFull, signedOut, network, other }

/// In memory, for tests and for simulating several devices.
class MemoryRemoteStore implements RemoteStore {
  final files = <String, Uint8List>{};

  @override
  Future<List<String>> list(String prefix) async => files.keys.where((k) => k.startsWith(prefix)).toList()..sort();

  @override
  Future<Uint8List?> read(String name) async => files[name];

  @override
  Future<void> write(String name, Uint8List bytes) async => files[name] = bytes;

  @override
  Future<void> delete(String name) async => files.remove(name);
}
