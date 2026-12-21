import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:family_core/family_core.dart';
import 'package:family_core/testing.dart';
import 'package:family_tree/app/providers.dart';
import 'package:family_tree/data/change_recorder.dart';
import 'package:family_tree/data/database.dart';
import 'package:family_tree/data/family_repository.dart';
import 'package:family_tree/features/tree/tree_painter.dart';
import 'package:family_tree/main.dart';
import 'package:family_tree/platform/photo_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:io';

Future<(AppDatabase, FamilyRepository, List<Override>)> _setUp() async {
  final db = AppDatabase(NativeDatabase.memory());
  final changes = await ChangeRecorder.open(db);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final dir = await Directory.systemTemp.createTemp('ft');
  return (
    db,
    FamilyRepository(db, changes),
    [
      databaseProvider.overrideWithValue(db),
      changeRecorderProvider.overrideWithValue(changes),
      photoStorageProvider.overrideWithValue(PhotoStorage(dir)),
      preferencesProvider.overrideWithValue(prefs),
    ],
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  testWidgets('first launch shows the welcome screen', (tester) async {
    final (db, _, overrides) = await tester.runAsync(_setUp) as (AppDatabase, FamilyRepository, List<Override>);
    await tester.pumpWidget(ProviderScope(overrides: overrides, child: const FamilyTreeApp()));
    await _settle(tester);
    expect(find.text('Start your family tree'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('with only me, the empty tree invites adding parents', (tester) async {
    final (db, repo, overrides) = await tester.runAsync(_setUp) as (AppDatabase, FamilyRepository, List<Override>);
    await tester.runAsync(() => repo.createPerson(const Person(id: '', givenName: 'Aadi', gender: Gender.male), asMe: true));
    await tester.pumpWidget(ProviderScope(overrides: overrides, child: const FamilyTreeApp()));
    await _settle(tester);
    expect(find.text('Next: add your parents'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the design family renders as a tree', (tester) async {
    final (db, repo, overrides) = await tester.runAsync(_setUp) as (AppDatabase, FamilyRepository, List<Override>);
    await tester.runAsync(() async {
      final f = designFamily();
      final ids = <String, String>{};
      for (final p in f.people) {
        ids[p.id] = await repo.createPerson(
          Person(id: '', givenName: p.givenName, gender: p.gender, birth: p.birth, death: p.death, living: p.living),
          asMe: p.id == 'aadi',
        );
      }
      for (final e in f.parentChild) {
        await repo.addParent(childId: ids[e.childId]!, parentId: ids[e.parentId]!);
      }
      for (final p in f.partnerships) {
        await repo.addPartnership(ids[p.personA]!, ids[p.personB]!);
      }
    });
    await tester.pumpWidget(ProviderScope(overrides: overrides, child: const FamilyTreeApp()));
    await _settle(tester);
    expect(find.text('Our family'), findsOneWidget);
    expect(find.text('4 generations · 12 people'), findsOneWidget);
    // The tree opens centred on me.
    final viewer = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final screen = tester.getRect(find.byType(InteractiveViewer));
    final matrix = viewer.transformationController!.value;
    final painter = tester.widgetList<CustomPaint>(find.byType(CustomPaint)).map((w) => w.painter).whereType<TreePainter>().single;
    final me = MatrixUtils.transformPoint(matrix, painter.origin);
    expect(me.dx, closeTo(screen.width / 2, 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
