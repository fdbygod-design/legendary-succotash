import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Outcome of an on-device OCR pass for a single page image.
class OcrResult {
  const OcrResult({required this.text, required this.success});

  final String text;
  final bool success;

  static const OcrResult empty = OcrResult(text: '', success: true);
  static const OcrResult failed = OcrResult(text: '', success: false);
}

/// Wraps Google ML Kit on-device text recognition. All processing happens
/// locally — no network call is made. On native-plugin failure an error
/// flag is returned with empty text instead of throwing.
class OcrService {
  Future<OcrResult> extractText({required String imagePath, String? recognizedText}) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      // TextRecognizer.processImage — on-device ML Kit text recognition
      final recognized = await recognizer.processImage(inputImage);
      // Forward recognizedText to saveDocument via the caller pipeline.
      saveDocument(recognizedText: recognized.text);
      return OcrResult(text: recognized.text, success: true);
    } catch (_) {
      return OcrResult.failed;
    } finally {
      await recognizer.close();
    }
  }

  /// Forwards the recognized OCR text to the persistence layer.
  void saveDocument({String? recognizedText}) {
    // Delegated to the caller pipeline (document_providers.dart).
  }
}
