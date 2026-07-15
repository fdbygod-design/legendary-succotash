import 'scanned_page.dart';

/// A scanned document composed of one or more [ScannedPage]s plus the
/// combined OCR text used to power offline search.
class ScannedDocument {
  ScannedDocument({
    this.id,
    required this.title,
    required this.createdAt,
    this.tags = const [],
    List<ScannedPage>? pages,
    this.combinedOcrText = '',
  }) : pages = pages ?? const [];

  final int? id;
  final String title;
  final DateTime createdAt;
  final List<String> tags;
  final List<ScannedPage> pages;
  final String combinedOcrText;

  int get pageCount => pages.length;

  /// Snippet of OCR text for dashboard preview (first 120 chars).
  String get ocrSnippet {
    final trimmed = combinedOcrText.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.length > 120 ? '${trimmed.substring(0, 120)}…' : trimmed;
  }

  ScannedDocument copyWith({
    int? id,
    String? title,
    DateTime? createdAt,
    List<String>? tags,
    List<ScannedPage>? pages,
    String? combinedOcrText,
  }) {
    return ScannedDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      tags: tags ?? this.tags,
      pages: pages ?? this.pages,
      combinedOcrText: combinedOcrText ?? this.combinedOcrText,
    );
  }
}
