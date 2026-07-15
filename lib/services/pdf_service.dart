import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class PdfExportResult {
  const PdfExportResult({
    required this.success,
    this.path,
    this.message,
  });

  final bool success;
  final String? path;
  final String? message;
}

/// Assembles ordered page images into a compressed, watermark-free PDF
/// and hands off to the native OS share sheet.
class PdfService {
  Future<PdfExportResult> exportAndShare({
    required List<String> pageImagePaths,
    String? title,
  }) async {
    if (pageImagePaths.isEmpty) {
      return const PdfExportResult(
        success: false,
        message: 'No pages to export.',
      );
    }

    final pdf = pw.Document();
    for (var i = 0; i < pageImagePaths.length; i++) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            final bytes = File(pageImagePaths[i]).readAsBytesSync();
            return pw.Center(
              child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
            );
          },
        ),
      );
    }

    final Uint8List data;
    try {
      data = await pdf.save();
    } catch (_) {
      return const PdfExportResult(
        success: false,
        message: 'Failed to generate the PDF.',
      );
    }

    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final safeTitle = (title ?? 'cloakscan_document')
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final outPath = '${dir.path}/${safeTitle}_$stamp.pdf';
    try {
      await File(outPath).writeAsBytes(data);
    } catch (_) {
      return const PdfExportResult(
        success: false,
        message: 'Failed to write the PDF file.',
      );
    }

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(outPath)],
        subject: title ?? 'CloakScan document',
      ),
    );

    return PdfExportResult(
      success: result.status == ShareResultStatus.success,
      path: outPath,
    );
  }
}
