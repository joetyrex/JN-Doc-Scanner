import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;

import '../../domain/repositories/repositories.dart';
import '../../core/exceptions.dart';

/// Implementation of PdfRepository
class PdfRepositoryImpl implements PdfRepository {
  static const _uuid = Uuid();

  @override
  Future<String> generatePdf({
    required List<String> imagePaths,
    required String outputPath,
    double quality = 0.75,
  }) async {
    try {
      if (imagePaths.isEmpty) {
        throw PdfGenerationException('No images provided for PDF generation');
      }

      final pdf = pw.Document();

      for (final imagePath in imagePaths) {
        final imageFile = File(imagePath);
        if (!await imageFile.exists()) {
          throw PdfGenerationException('Image file not found: $imagePath');
        }

        final bytes = await imageFile.readAsBytes();
        final image = img.decodeImage(bytes);

        if (image == null) {
          throw PdfGenerationException('Failed to decode image: $imagePath');
        }

        // Compress image based on quality
        final compressedImage = _compressImage(image, quality);
        final imageBytes = img.encodeJpg(compressedImage, quality: (quality * 100).toInt());

        final pdfImage = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (context) {
              return pw.Center(
                child: pw.Image(pdfImage),
              );
            },
          ),
        );
      }

      // Save PDF
      final pdfBytes = await pdf.save();
      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(pdfBytes);

      return outputPath;
    } catch (e) {
      throw PdfGenerationException('Failed to generate PDF: $e');
    }
  }

  @override
  Future<List<String>> extractImagesFromPdf(String pdfPath) async {
    try {
      final pdfFile = File(pdfPath);
      if (!await pdfFile.exists()) {
        throw PdfGenerationException('PDF file not found: $pdfPath');
      }

      // For now, return the PDF path itself
      // Full implementation would extract images from PDF
      return [pdfPath];
    } catch (e) {
      throw PdfGenerationException('Failed to extract images from PDF: $e');
    }
  }

  @override
  Future<int> getPageCount(String pdfPath) async {
    try {
      final pdfFile = File(pdfPath);
      if (!await pdfFile.exists()) {
        throw PdfGenerationException('PDF file not found: $pdfPath');
      }

      // Simplified - would need proper PDF parsing
      // For now, return 1 as placeholder
      return 1;
    } catch (e) {
      throw PdfGenerationException('Failed to get page count: $e');
    }
  }

  @override
  Future<void> addPageToPdf({
    required String pdfPath,
    required String imagePath,
    int position = -1,
  }) async {
    try {
      final pdfFile = File(pdfPath);
      if (!await pdfFile.exists()) {
        throw PdfGenerationException('PDF file not found: $pdfPath');
      }

      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw PdfGenerationException('Image file not found: $imagePath');
      }

      // Simplified implementation
      // Full implementation would merge PDFs properly
    } catch (e) {
      throw PdfGenerationException('Failed to add page to PDF: $e');
    }
  }

  @override
  Future<void> removePageFromPdf(String pdfPath, int pageIndex) async {
    try {
      final pdfFile = File(pdfPath);
      if (!await pdfFile.exists()) {
        throw PdfGenerationException('PDF file not found: $pdfPath');
      }

      // Simplified - would need proper PDF manipulation
      // Full implementation would remove specific page
    } catch (e) {
      throw PdfGenerationException('Failed to remove page from PDF: $e');
    }
  }

  @override
  Future<void> reorderPagesInPdf(String pdfPath, List<int> newOrder) async {
    try {
      final pdfFile = File(pdfPath);
      if (!await pdfFile.exists()) {
        throw PdfGenerationException('PDF file not found: $pdfPath');
      }

      // Simplified - would need proper PDF manipulation
      // Full implementation would reorder pages
    } catch (e) {
      throw PdfGenerationException('Failed to reorder pages in PDF: $e');
    }
  }

  /// Compress image based on quality setting
  img.Image _compressImage(img.Image image, double quality) {
    // Resize if too large
    int width = image.width;
    int height = image.height;

    const maxWidth = 2000;
    const maxHeight = 2000;

    if (width > maxWidth || height > maxHeight) {
      final ratio = (maxWidth / width).clamp(0.1, 1.0);
      final ratio2 = (maxHeight / height).clamp(0.1, 1.0);
      final finalRatio = ratio < ratio2 ? ratio : ratio2;

      width = (width * finalRatio).toInt();
      height = (height * finalRatio).toInt();

      return img.copyResize(
        image,
        width: width,
        height: height,
        interpolation: img.Interpolation.linear,
      );
    }

    return image;
  }
}
