import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/scanned_document.dart';
import '../data/models/scanned_page.dart';
import '../services/image_filter_service.dart';
import '../services/ocr_service.dart';
import 'database_provider.dart';

final ocrServiceProvider = Provider<OcrService>((ref) => OcrService());
final imageFilterServiceProvider =
    Provider<ImageFilterService>((ref) => ImageFilterService());

/// Live, reactive stream of all saved documents for the dashboard.
final documentListProvider =
    StreamProvider.autoDispose<List<ScannedDocument>>((ref) {
  final dao = ref.watch(documentDaoProvider);
  return dao.watchDocuments();
});

/// Offline OCR-text/title search. Empty query yields an empty list so the
/// dashboard can fall back to the full document list.
final searchResultsProvider =
    FutureProvider.autoDispose.family<List<ScannedDocument>, String>(
        (ref, query) async {
  final trimmed = query.trim();
  if (trimmed.isEmpty) {
    return const [];
  }
  final dao = ref.watch(documentDaoProvider);
  return dao.searchDocuments(trimmed);
});

/// Save pipeline: run OCR per page, persist the document and its pages.
/// Exposes explicit loading/error states for the review screen.
class DocumentSaveNotifier extends AsyncNotifier<ScannedDocument?> {
  @override
  FutureOr<ScannedDocument?> build() => null;

  /// Runs on-device OCR over every page, then forwards the combined
  /// recognized text to [saveDocument].
  Future<ScannedDocument?> runOcrAndSave({
    required List<ScannedPage> pages,
    required String title,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final ocr = ref.read(ocrServiceProvider);
      final enriched = <ScannedPage>[];
      final buffer = StringBuffer();
      for (final page in pages) {
        final result = await ocr.extractText(imagePath: page.imagePath);
        enriched.add(page.copyWith(ocrText: result.text));
        buffer.writeln(result.text);
      }
      final recognizedText = buffer.toString().trimRight();
      return extractText(
        pages: enriched,
        title: title,
        recognizedText: recognizedText,
      );
    });
    final value = state.value;
    if (value != null) {
      ref.invalidate(documentListProvider);
    }
    return value;
  }

  /// Persists a document using the already-extracted [recognizedText].
  Future<ScannedDocument> extractText({
    required List<ScannedPage> pages,
    required String title,
    required String recognizedText,
  }) {
    return saveDocument(
      pages: pages,
      title: title,
      recognizedText: recognizedText,
    );
  }

  Future<ScannedDocument> saveDocument({
    required List<ScannedPage> pages,
    required String title,
    required String recognizedText,
  }) async {
    final dao = ref.read(documentDaoProvider);
    final doc = ScannedDocument(
      title: title.isEmpty ? 'Untitled' : title,
      createdAt: DateTime.now(),
      pages: pages,
      combinedOcrText: recognizedText,
    );
    final id = await dao.saveDocument(doc);
    return doc.copyWith(id: id, pages: pages);
  }

  Future<void> deleteDocument(int id) async {
    final dao = ref.read(documentDaoProvider);
    await dao.deleteDocument(id);
    ref.invalidate(documentListProvider);
  }
}

final documentSaveProvider =
    AsyncNotifierProvider<DocumentSaveNotifier, ScannedDocument?>(
        DocumentSaveNotifier.new);
