import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class PdfToImageConverter {
  /// Generates a cover image for a PDF file
  static Future<File?> extractFirstPageAsImage(File pdfFile) async {
    try {
      return await _createPdfPlaceholderImage();
    } catch (e) {
      print('Error generating PDF cover: $e');
      return null;
    }
  }

  /// Creates a styled placeholder book cover image for PDF documents
  static Future<File> _createPdfPlaceholderImage() async {
    const int width = 300;
    const int height = 400;

    // Create a new image with gradient background
    img.Image image = img.Image(width: width, height: height);

    // Create gradient effect (blue to indigo)
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final ratio = y / height;
        // Blend from blue (#2563EB) to indigo (#4F46E5)
        final r = (37 + (79 - 37) * ratio).toInt();
        final g = (99 + (70 - 99) * ratio).toInt();
        final b = (235 + (229 - 235) * ratio).toInt();

        image.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    // Draw decorative border
    img.drawRect(
      image,
      x1: 10,
      y1: 10,
      x2: width - 10,
      y2: height - 10,
      color: img.ColorRgba8(255, 255, 255, 80),
      thickness: 2,
    );

    // Draw simple rectangles as "PDF" text placeholder
    _drawSimpleText(image, width, height);

    // Save to temporary file
    final tempDir = await getTemporaryDirectory();
    final pdfCoverFile = File(
      '${tempDir.path}/pdf_cover_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await pdfCoverFile.writeAsBytes(img.encodePng(image));

    return pdfCoverFile;
  }

  /// Draws simple text-like shapes on the image
  static void _drawSimpleText(img.Image image, int width, int height) {
    final textColor = img.ColorRgba8(255, 255, 255, 255);

    // Draw "P" shape for PDF
    // Vertical line
    for (int y = 130; y < 200; y++) {
      image.setPixelRgba(
        120,
        y,
        textColor.r,
        textColor.g,
        textColor.b,
        textColor.a,
      );
    }
    // Top curve
    for (int x = 120; x < 150; x++) {
      image.setPixelRgba(
        x,
        130,
        textColor.r,
        textColor.g,
        textColor.b,
        textColor.a,
      );
      image.setPixelRgba(
        x,
        160,
        textColor.r,
        textColor.g,
        textColor.b,
        textColor.a,
      );
    }
    image.setPixelRgba(
      150,
      145,
      textColor.r,
      textColor.g,
      textColor.b,
      textColor.a,
    );

    // Draw simple box outline for Document
    img.drawRect(
      image,
      x1: 110,
      y1: 210,
      x2: 190,
      y2: 270,
      color: textColor,
      thickness: 2,
    );

    // Add "PDF" text inside using simple rectangles
    _drawLetter(image, 'P', 100, 140, textColor);
  }

  /// Helper to draw simple letter shapes
  static void _drawLetter(
    img.Image image,
    String letter,
    int x,
    int y,
    img.ColorRgba8 color,
  ) {
    // Draw simple rectangular bars to represent letters
    if (letter == 'P') {
      // Vertical bar
      for (int dy = 0; dy < 50; dy++) {
        image.setPixelRgba(x, y + dy, color.r, color.g, color.b, color.a);
      }
      // Top horizontal bar
      for (int dx = 0; dx < 30; dx++) {
        image.setPixelRgba(x + dx, y, color.r, color.g, color.b, color.a);
        image.setPixelRgba(x + dx, y + 15, color.r, color.g, color.b, color.a);
      }
    }
  }

  /// Gets metadata about the PDF file
  static Future<Map<String, dynamic>> getPdfMetadata(File pdfFile) async {
    try {
      final stat = await pdfFile.stat();
      return {
        'filename': pdfFile.path.split('/').last,
        'size': stat.size,
        'modified': stat.modified,
      };
    } catch (e) {
      print('Error getting PDF metadata: $e');
      return {};
    }
  }
}
