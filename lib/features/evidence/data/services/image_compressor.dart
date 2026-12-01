import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;

/// Result of compressing an evidence photo in a background isolate (`A-15`, `M2-04`).
final class CompressedImageResult {
  const CompressedImageResult({
    required this.outputPath,
    required this.sha256,
    required this.sizeBytes,
    required this.wasCompressed,
  });

  final String outputPath;
  final String sha256;
  final int sizeBytes;
  final bool wasCompressed;
}

/// Compresses evidence photos to longest edge ≤ 2560 px, JPEG q=85 in a
/// background isolate, stripping non-orientation EXIF (`A-15`, `SEC-10`).
abstract final class ImageCompressor {
  static const int maxLongestEdge = 2560;
  static const int jpegQuality = 85;

  static Future<CompressedImageResult> compressToFile({
    required String sourcePath,
    required String outputPath,
    int maxEdge = maxLongestEdge,
    int quality = jpegQuality,
  }) {
    return Isolate.run(
      () => _compressSync(sourcePath, outputPath, maxEdge, quality),
    );
  }

  static CompressedImageResult _compressSync(
    String sourcePath,
    String outputPath,
    int maxEdge,
    int quality,
  ) {
    final sourceBytes = File(sourcePath).readAsBytesSync();
    final decoded = img.decodeImage(sourceBytes);

    if (decoded == null) {
      // Non-decodable bytes (e.g. synthetic fixtures in tests): copy verbatim.
      File(outputPath).writeAsBytesSync(sourceBytes);
      return CompressedImageResult(
        outputPath: outputPath,
        sha256: sha256.convert(sourceBytes).toString(),
        sizeBytes: sourceBytes.length,
        wasCompressed: false,
      );
    }

    var working = img.bakeOrientation(decoded);
    final w = working.width;
    final h = working.height;
    if (w > maxEdge || h > maxEdge) {
      if (w >= h) {
        working = img.copyResize(working, width: maxEdge);
      } else {
        working = img.copyResize(working, height: maxEdge);
      }
    }

    // Re-encoding strips EXIF metadata while orientation is already baked.
    final encoded = img.encodeJpg(working, quality: quality);
    File(outputPath).writeAsBytesSync(encoded);
    return CompressedImageResult(
      outputPath: outputPath,
      sha256: sha256.convert(encoded).toString(),
      sizeBytes: encoded.length,
      wasCompressed: true,
    );
  }
}
