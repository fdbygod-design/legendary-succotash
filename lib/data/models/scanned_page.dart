/// Image-processing filter applied to a scanned page before OCR/export.
enum PageFilter { original, grayscale, mono }

PageFilter pageFilterFromString(String value) {
  switch (value) {
    case 'grayscale':
      return PageFilter.grayscale;
    case 'mono':
      return PageFilter.mono;
    default:
      return PageFilter.original;
  }
}

String pageFilterToString(PageFilter filter) {
  switch (filter) {
    case PageFilter.grayscale:
      return 'grayscale';
    case PageFilter.mono:
      return 'mono';
    case PageFilter.original:
      return 'original';
  }
}

/// A single scanned page belonging to a document.
class ScannedPage {
  ScannedPage({
    this.id,
    required this.documentId,
    required this.imagePath,
    this.ocrText = '',
    this.orderIndex = 0,
    this.appliedFilter = PageFilter.original,
    this.rotationTurns = 0,
  });

  final int? id;
  final int documentId;
  final String imagePath;
  final String ocrText;
  final int orderIndex;
  final PageFilter appliedFilter;
  final int rotationTurns;

  ScannedPage copyWith({
    int? id,
    int? documentId,
    String? imagePath,
    String? ocrText,
    int? orderIndex,
    PageFilter? appliedFilter,
    int? rotationTurns,
  }) {
    return ScannedPage(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      imagePath: imagePath ?? this.imagePath,
      ocrText: ocrText ?? this.ocrText,
      orderIndex: orderIndex ?? this.orderIndex,
      appliedFilter: appliedFilter ?? this.appliedFilter,
      rotationTurns: rotationTurns ?? this.rotationTurns,
    );
  }

  ScannedPage reorderTo(int index) => copyWith(orderIndex: index);
}
