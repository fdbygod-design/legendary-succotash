import 'dart:io';

import 'package:folio_studio/core/models/chat_message.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds an industry-standard screenplay PDF (Courier, centered character
/// cues, indented dialogue, full-width action blocks) from a chat transcript,
/// then writes it to a temp file for the native share sheet.
class PdfExportService {
  Future<String> buildScreenplayPdf({
    required String title,
    required List<ChatMessage> messages,
  }) async {
    final pdf = pw.Document();
    final courier = pw.Font.courier();
    final courierBold = pw.Font.courierBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(72),
        header: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 12),
          child: pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(
              font: courierBold,
              fontSize: 14,
              color: PdfColors.black,
            ),
          ),
        ),
        build: (context) => [
          for (final message in messages) _buildBlock(message, courier),
        ],
      ),
    );

    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/folio_screenplay_$stamp.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  pw.Widget _buildBlock(ChatMessage message, pw.Font courier) {
    if (message.blockType == MessageBlockType.action) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 8),
        child: pw.Text(
          message.content,
          style: pw.TextStyle(
            font: courier,
            fontSize: 12,
            lineSpacing: 1.5,
            color: PdfColors.black,
          ),
        ),
      );
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(
            child: pw.Text(
              message.speaker.toUpperCase(),
              style: pw.TextStyle(
                font: courier,
                fontSize: 12,
                color: PdfColors.black,
              ),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 72),
            child: pw.Text(
              message.content,
              style: pw.TextStyle(
                font: courier,
                fontSize: 12,
                lineSpacing: 1.4,
                color: PdfColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
