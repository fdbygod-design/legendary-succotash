import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/models/scanned_page.dart';

enum ScanStatus { success, permissionDenied, cancelled, error }

class ScanSession {
  const ScanSession({
    this.status = ScanStatus.error,
    this.pages = const [],
    this.message,
  });

  final ScanStatus status;
  final List<ScannedPage> pages;
  final String? message;

  bool get isSuccess => status == ScanStatus.success;
}

/// Launches the native document-scanner UI (VisionKit on iOS, ML Kit
/// Document Scanner on Android) for edge detection, perspective
/// correction, and multi-page auto-capture.
class ScanService {
  Future<ScanSession> startScan({List<String>? imagesPath}) async {
    final permission = await Permission.camera.request();
    if (permission.isDenied || permission.isPermanentlyDenied) {
      return const ScanSession(
        status: ScanStatus.permissionDenied,
        message: 'Camera access was denied. Enable it in Settings to scan.',
      );
    }

    try {
      if (imagesPath == null || imagesPath.isEmpty) {
        final captured =
            await CunningDocumentScanner.getPictures(noOfPages: 100);
        imagesPath = captured ?? const [];
      }
    } on CunningDocumentScannerException {
      return const ScanSession(
        status: ScanStatus.error,
        message: 'The document scanner could not start.',
      );
    } catch (_) {
      return const ScanSession(
        status: ScanStatus.error,
        message: 'An unexpected scanner error occurred.',
      );
    }

    if (imagesPath.isEmpty) {
      return const ScanSession(status: ScanStatus.cancelled);
    }

    final pages = await addScannedPages(imagesPath);
    return ScanSession(status: ScanStatus.success, pages: pages);
  }

  /// Converts captured image file paths into ordered [ScannedPage] models.
  Future<List<ScannedPage>> addScannedPages(List<String> imagesPath) async {
    return [
      for (var i = 0; i < imagesPath.length; i++)
        ScannedPage(documentId: 0, imagePath: imagesPath[i], orderIndex: i),
    ];
  }
}
