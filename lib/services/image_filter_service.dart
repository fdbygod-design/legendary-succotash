import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../data/models/scanned_page.dart';

/// Applies Black & White / Grayscale / Original filters and rotation to a
/// page image file, writing the result to a new local file path.
class ImageFilterService {
  Future<String> process({
    required String sourcePath,
    PageFilter filter = PageFilter.original,
    int rotationTurns = 0,
  }) async {
    final decoded = await img.decodeImageFile(sourcePath);
    if (decoded == null) {
      return sourcePath;
    }

    var output = decoded;
    switch (filter) {
      case PageFilter.mono:
        output = img.luminanceThreshold(img.grayscale(output), threshold: 0.5);
        break;
      case PageFilter.grayscale:
        output = img.grayscale(output);
        break;
      case PageFilter.original:
        break;
    }

    final turns = rotationTurns % 4;
    if (turns != 0) {
      output = img.copyRotate(output, angle: turns * 90.0);
    }

    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final outPath = '${dir.path}/cloakscan_page_$stamp.jpg';
    final saved = await img.encodeJpgFile(outPath, output, quality: 85);
    if (!saved) {
      return sourcePath;
    }
    return outPath;
  }

  Future<String> applyFilter(String sourcePath, PageFilter filter) =>
      process(sourcePath: sourcePath, filter: filter);

  Future<String> rotate(String sourcePath, int rotationTurns) =>
      process(sourcePath: sourcePath, rotationTurns: rotationTurns);
}
