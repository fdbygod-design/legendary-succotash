import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// In-progress scene drafts cached locally so an unsent scene survives a
/// network drop or app restart before it commits to Firestore.
class DraftScenes extends Table {
  TextColumn get id => text()();
  TextColumn get scenarioId => text()();
  TextColumn get title => text()();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Draft chat blocks queued for the next Firestore commit.
class DraftMessages extends Table {
  TextColumn get id => text()();
  TextColumn get sceneId => text()();
  TextColumn get speaker => text()();
  TextColumn get role => text()();
  TextColumn get blockType => text()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [DraftScenes, DraftMessages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Stream<List<DraftMessage>> watchDraftMessages(String sceneId) {
    final query = select(draftMessages)
      ..where((t) => t.sceneId.equals(sceneId))
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]);
    return query.watch();
  }

  Stream<List<DraftScene>> watchDraftScenes() {
    final query = select(draftScenes)
      ..orderBy([
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  /// Caches a draft message, upserting on primary key so re-entrancy is safe.
  Future<void> cacheDraftMessage(DraftMessage entry) async {
    await insertOrUpdate(
      DraftMessagesCompanion(
        id: Value(entry.id),
        sceneId: Value(entry.sceneId),
        speaker: Value(entry.speaker),
        role: Value(entry.role),
        blockType: Value(entry.blockType),
        content: Value(entry.content),
        createdAt: Value(entry.createdAt),
      ),
    );
  }

  /// Atomic upsert wrapper around Drift's conflict-update insert.
  Future<void> insertOrUpdate(DraftMessagesCompanion entry) async {
    await into(draftMessages).insertOnConflictUpdate(entry);
  }

  Future<void> cacheDraftScene(DraftScene entry) async {
    await into(draftScenes).insertOnConflictUpdate(
          DraftScenesCompanion(
            id: Value(entry.id),
            scenarioId: Value(entry.scenarioId),
            title: Value(entry.title),
            updatedAt: Value(entry.updatedAt),
          ),
        );
  }

  Future<void> clearDraftScene(String sceneId) async {
    await (delete(draftMessages)..where((t) => t.sceneId.equals(sceneId)))
        .go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'folio_studio.sqlite'));
    return NativeDatabase(file);
  });
}
