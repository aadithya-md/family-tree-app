import 'dart:convert';

import 'package:family_core/family_core.dart';

import 'database.dart';

/// Stamps each write with a clock value and appends it to the change log in the same transaction.
class ChangeRecorder {
  ChangeRecorder._(this.db, this.deviceId, this._clock);

  final AppDatabase db;
  final String deviceId;
  final HlcClock _clock;

  static Future<ChangeRecorder> open(AppDatabase db) async {
    var device = await _meta(db, 'device_id');
    if (device == null) {
      device = uuidV7().substring(24);
      await db.into(db.appMeta).insertOnConflictUpdate(AppMetaCompanion.insert(key: 'device_id', value: device));
    }
    final last = await _meta(db, 'last_hlc');
    return ChangeRecorder._(db, device, HlcClock(device, last: last == null ? null : Hlc.parse(last)));
  }

  static Future<String?> _meta(AppDatabase db, String key) async {
    final row = await (db.select(db.appMeta)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  String tick() => _clock.now().toString();

  /// Moves the clock past a value received from another device, and remembers it for the other
  /// engine (app or background backup) sharing this database.
  Future<void> observe(String hlc) async {
    _clock.receive(Hlc.parse(hlc));
    final now = _clock.now().toString();
    await db.into(db.appMeta).insertOnConflictUpdate(AppMetaCompanion.insert(key: 'last_hlc', value: now));
  }

  /// Picks up a clock moved by the other engine since this one started.
  Future<void> catchUp() async {
    final last = await _meta(db, 'last_hlc');
    if (last != null) _clock.receive(Hlc.parse(last));
  }

  Future<void> record(String entity, String rowKey, String op, Map<String, Object?> fields, String hlc) async {
    await db
        .into(db.changeLog)
        .insert(
          ChangeLogCompanion.insert(entity: entity, rowKey: rowKey, op: op, fields: jsonEncode(fields), hlc: hlc, deviceId: deviceId),
        );
    await db.into(db.appMeta).insertOnConflictUpdate(AppMetaCompanion.insert(key: 'last_hlc', value: hlc));
    await db
        .into(db.appMeta)
        .insertOnConflictUpdate(AppMetaCompanion.insert(key: 'last_change_at', value: DateTime.now().toUtc().toIso8601String()));
  }
}
