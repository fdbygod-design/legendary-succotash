import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/scanned_page.dart';
import 'document_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Documents, Pages],
  daos: [DocumentDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

DatabaseConnection _openConnection() {
  return driftDatabase(name: 'cloakscan');
}

/// Table for scanned documents (the dashboard's searchable index).
@DataClassName('DocumentRow')
class Documents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withDefault(const Constant('Untitled'))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get combinedOcrText =>
      text().withDefault(const Constant(''))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  IntColumn get pageCount => integer().withDefault(const Constant(0))();
}

/// Table for individual pages belonging to a document.
@DataClassName('PageRow')
class Pages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get documentId => integer().references(Documents, #id)();
  TextColumn get imagePath => text()();
  TextColumn get ocrText => text().withDefault(const Constant(''))();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  TextColumn get appliedFilter =>
      text().withDefault(const Constant('original'))();
  IntColumn get rotationTurns => integer().withDefault(const Constant(0))();
}

extension PageRowMapper on PageRow {
  ScannedPage toModel() => ScannedPage(
        id: id,
        documentId: documentId,
        imagePath: imagePath,
        ocrText: ocrText,
        orderIndex: orderIndex,
        appliedFilter: pageFilterFromString(appliedFilter),
        rotationTurns: rotationTurns,
      );
}
