import 'package:drift/drift.dart';

import '../models/scanned_document.dart';
import '../models/scanned_page.dart';
import 'app_database.dart';

part 'document_dao.g.dart';

@DriftAccessor(tables: [Documents, Pages])
class DocumentDao extends DatabaseAccessor<AppDatabase> with _$DocumentDaoMixin {
  DocumentDao(super.db);

  AppDatabase get database => attachedDatabase;

  Stream<List<ScannedDocument>> watchDocuments() {
    final query = select(documents)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_rowToDocument).toList());
  }

  Future<List<ScannedDocument>> allDocuments() async {
    final query = select(documents)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rows = await query.get();
    return rows.map(_rowToDocument).toList();
  }

  Future<ScannedDocument?> documentById(int id) async {
    final doc =
        await (select(documents)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (doc == null) return null;
    final pages = await pagesForDocument(id);
    return _rowToDocument(doc).copyWith(pages: pages);
  }

  Future<List<ScannedPage>> pagesForDocument(int documentId) async {
    final query = select(pages)
      ..where((t) => t.documentId.equals(documentId))
      ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]);
    final rows = await query.get();
    return rows.map((p) => p.toModel()).toList();
  }

  Stream<List<ScannedPage>> watchPages(int documentId) {
    final query = select(pages)
      ..where((t) => t.documentId.equals(documentId))
      ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]);
    return query.watch().map((rows) => rows.map((p) => p.toModel()).toList());
  }

  /// LIKE-based search across title and combined OCR text — fully offline.
  Future<List<ScannedDocument>> searchDocuments(String query) async {
    final pattern = '%${query.toLowerCase()}%';
    final result = await (select(documents)
          ..where((t) =>
              t.title.lower().like(pattern) |
              t.combinedOcrText.lower().like(pattern))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return result.map(_rowToDocument).toList();
  }

  /// Persists a document and its pages, upserting on primary-key conflict.
  Future<int> saveDocument(ScannedDocument document) async {
    final tagsCsv = document.tags.join(',');
    final companion = DocumentsCompanion(
      id: document.id == null ? const Value.absent() : Value(document.id!),
      title: Value(document.title),
      createdAt: Value(document.createdAt),
      combinedOcrText: Value(document.combinedOcrText),
      tags: Value(tagsCsv),
      pageCount: Value(document.pageCount),
    );
    final documentId = await into(documents).insertOnConflictUpdate(companion);

    if (document.id != null) {
      await (delete(pages)..where((t) => t.documentId.equals(document.id!)))
          .go();
    }

    for (var i = 0; i < document.pages.length; i++) {
      final page = document.pages[i];
      final pageCompanion = PagesCompanion(
        documentId: Value(documentId),
        imagePath: Value(page.imagePath),
        ocrText: Value(page.ocrText),
        orderIndex: Value(i),
        appliedFilter: Value(pageFilterToString(page.appliedFilter)),
        rotationTurns: Value(page.rotationTurns),
      );
      await into(pages).insert(pageCompanion);
    }
    return documentId;
  }

  Future<int> deleteDocument(int id) async {
    await (delete(pages)..where((t) => t.documentId.equals(id))).go();
    return (delete(documents)..where((t) => t.id.equals(id))).go();
  }

  Future<void> renameDocument(int id, String title) async {
    await (update(documents)..where((t) => t.id.equals(id)))
        .write(DocumentsCompanion(title: Value(title)));
  }

  ScannedDocument _rowToDocument(DocumentRow row) {
    final tags = row.tags.isEmpty
        ? <String>[]
        : row.tags.split(',').where((e) => e.isNotEmpty).toList();
    return ScannedDocument(
      id: row.id,
      title: row.title,
      createdAt: row.createdAt,
      tags: tags,
      combinedOcrText: row.combinedOcrText,
    );
  }
}
