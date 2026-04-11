import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/scanned_document.dart';
import '../../domain/repositories/repositories.dart';
import '../../core/exceptions.dart';

/// Implementation of ImageProcessingRepository
class ImageProcessingRepositoryImpl implements ImageProcessingRepository {
  static const _uuid = Uuid();

  @override
  Future<String> applyFilter(String imagePath, DocumentFilter filter) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw ImageProcessingException('Image file not found: $imagePath');
      }

      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      img.Image processedImage;

      switch (filter) {
        case DocumentFilter.original:
          processedImage = image;
          break;
        case DocumentFilter.autoEnhance:
          processedImage = _autoEnhance(image);
          break;
        case DocumentFilter.blackAndWhite:
          processedImage = _blackAndWhite(image);
          break;
        case DocumentFilter.grayscale:
          processedImage = _grayscale(image);
          break;
        case DocumentFilter.magicColor:
          processedImage = _magicColor(image);
          break;
      }

      // Save processed image
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/${_uuid.v4()}.jpg';
      final outputBytes = img.encodeJpg(processedImage, quality: 85);
      await File(outputPath).writeAsBytes(outputBytes);

      return outputPath;
    } catch (e) {
      throw ImageProcessingException('Failed to apply filter: $e');
    }
  }

  @override
  Future<String> detectEdges(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw ImageProcessingException('Image file not found: $imagePath');
      }

      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // Apply edge detection using Sobel operator
      final edgeDetected = _sobelEdgeDetection(image);

      // Save edge detected image
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/edge_${_uuid.v4()}.jpg';
      final outputBytes = img.encodeJpg(edgeDetected, quality: 85);
      await File(outputPath).writeAsBytes(outputBytes);

      return outputPath;
    } catch (e) {
      throw ImageProcessingException('Failed to detect edges: $e');
    }
  }

  @override
  Future<String> applyPerspectiveCorrection(
    String imagePath,
    List<Offset> corners,
  ) async {
    try {
      if (corners.length != 4) {
        throw ImageProcessingException('Exactly 4 corners required');
      }

      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw ImageProcessingException('Image file not found: $imagePath');
      }

      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // Sort corners: top-left, top-right, bottom-right, bottom-left
      final sortedCorners = _sortCorners(corners);

      // Calculate output dimensions
      final width1 = (sortedCorners[1].dx - sortedCorners[0].dx).abs();
      final width2 = (sortedCorners[3].dx - sortedCorners[2].dx).abs();
      final height1 = (sortedCorners[2].dy - sortedCorners[1].dy).abs();
      final height2 = (sortedCorners[3].dy - sortedCorners[0].dy).abs();

      final maxWidth = width1 > width2 ? width1.toInt() : width2.toInt();
      final maxHeight = height1 > height2 ? height1.toInt() : height2.toInt();

      // Apply perspective transform
      final corrected = _perspectiveTransform(image, sortedCorners, maxWidth, maxHeight);

      // Save corrected image
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/corrected_${_uuid.v4()}.jpg';
      final outputBytes = img.encodeJpg(corrected, quality: 90);
      await File(outputPath).writeAsBytes(outputBytes);

      return outputPath;
    } catch (e) {
      throw ImageProcessingException('Failed to apply perspective correction: $e');
    }
  }

  @override
  Future<String> generateThumbnail(String imagePath, {int size = 200}) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw ImageProcessingException('Image file not found: $imagePath');
      }

      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // Resize to thumbnail size maintaining aspect ratio
      final thumbnail = img.copyResize(
        image,
        width: size,
        height: size,
        interpolation: img.Interpolation.linear,
      );

      // Save thumbnail
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/thumb_${_uuid.v4()}.jpg';
      final outputBytes = img.encodeJpg(thumbnail, quality: 75);
      await File(outputPath).writeAsBytes(outputBytes);

      return outputPath;
    } catch (e) {
      throw ImageProcessingException('Failed to generate thumbnail: $e');
    }
  }

  @override
  Future<String> enhanceImage(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw ImageProcessingException('Image file not found: $imagePath');
      }

      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // Apply auto enhancement
      final enhanced = _autoEnhance(image);

      // Save enhanced image
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/enhanced_${_uuid.v4()}.jpg';
      final outputBytes = img.encodeJpg(enhanced, quality: 90);
      await File(outputPath).writeAsBytes(outputBytes);

      return outputPath;
    } catch (e) {
      throw ImageProcessingException('Failed to enhance image: $e');
    }
  }

  // ============ Private Filter Methods ============

  /// Auto enhance image
  img.Image _autoEnhance(img.Image image) {
    var result = img.copyResize(image, width: image.width, height: image.height);
    result = _adjustContrast(result, 1.2);
    result = _sharpen(result);
    return result;
  }

  /// Black and white high contrast
  img.Image _blackAndWhite(img.Image image) {
    var result = img.grayscale(image);
    result = _adjustContrast(result, 1.5);
    
    for (int y = 0; y < result.height; y++) {
      for (int x = 0; x < result.width; x++) {
        final pixel = result.getPixel(x, y);
        final luminance = pixel.r * 0.299 + pixel.g * 0.587 + pixel.b * 0.114;
        final value = luminance > 128 ? 255 : 0;
        result.setPixelRgba(x, y, value, value, value, pixel.a);
      }
    }
    
    return result;
  }

  /// Grayscale
  img.Image _grayscale(img.Image image) {
    return img.grayscale(image);
  }

  /// Magic color (enhanced colors like CamScanner)
  img.Image _magicColor(img.Image image) {
    var result = img.copyResize(image, width: image.width, height: image.height);
    result = _adjustSaturation(result, 1.3);
    result = _adjustContrast(result, 1.15);
    result = img.adjustColor(result, brightness: 1.05);
    return result;
  }

  /// Sobel edge detection
  img.Image _sobelEdgeDetection(img.Image image) {
    final gray = img.grayscale(image);
    final result = img.Image(width: image.width, height: image.height);

    final sobelX = [-1, 0, 1, -2, 0, 2, -1, 0, 1];
    final sobelY = [-1, -2, -1, 0, 0, 0, 1, 2, 1];

    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        int gx = 0;
        int gy = 0;

        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            final pixel = gray.getPixel(x + kx, y + ky);
            final intensity = pixel.r.toInt();
            final index = (ky + 1) * 3 + (kx + 1);
            gx += intensity * sobelX[index];
            gy += intensity * sobelY[index];
          }
        }

        final magnitude = ((gx * gx + gy * gy).toDouble().clamp(0, 255)).toInt();
        final edgeValue = 255 - magnitude;
        
        result.setPixelRgba(x, y, edgeValue, edgeValue, edgeValue, 255);
      }
    }

    return result;
  }

  /// Perspective transform (simplified version)
  img.Image _perspectiveTransform(
    img.Image image,
    List<Offset> corners,
    int width,
    int height,
  ) {
    final result = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final srcX = _interpolate(corners[0].dx, corners[1].dx, corners[3].dx, corners[2].dx, x / width, y / height);
        final srcY = _interpolate(corners[0].dy, corners[1].dy, corners[3].dy, corners[2].dy, x / width, y / height);

        final clampedX = (srcX.clamp(0, image.width - 1)).toInt();
        final clampedY = (srcY.clamp(0, image.height - 1)).toInt();

        final pixel = image.getPixel(clampedX, clampedY);
        result.setPixelRgba(x, y, pixel.r, pixel.g, pixel.b, pixel.a);
      }
    }

    return result;
  }

  double _interpolate(double v00, double v10, double v01, double v11, double tx, double ty) {
    return v00 * (1 - tx) * (1 - ty) + v10 * tx * (1 - ty) + v01 * (1 - tx) * ty + v11 * tx * ty;
  }

  /// Adjust contrast
  img.Image _adjustContrast(img.Image image, double factor) {
    final result = img.Image(width: image.width, height: image.height);
    final factor2 = (259 * (factor * 255 + 255)) / (255 * (259 - factor * 255));

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final newR = (factor2 * (pixel.r - 128) + 128).clamp(0, 255).toInt();
        final newG = (factor2 * (pixel.g - 128) + 128).clamp(0, 255).toInt();
        final newB = (factor2 * (pixel.b - 128) + 128).clamp(0, 255).toInt();
        result.setPixelRgba(x, y, newR, newG, newB, pixel.a);
      }
    }

    return result;
  }

  /// Sharpen image
  img.Image _sharpen(img.Image image) {
    var result = img.Image(width: image.width, height: image.height);
    
    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        final center = image.getPixel(x, y);
        final top = image.getPixel(x, y - 1);
        final bottom = image.getPixel(x, y + 1);
        final left = image.getPixel(x - 1, y);
        final right = image.getPixel(x + 1, y);
        
        final newR = (5 * center.r - top.r - bottom.r - left.r - right.r).clamp(0, 255).toInt();
        final newG = (5 * center.g - top.g - bottom.g - left.g - right.g).clamp(0, 255).toInt();
        final newB = (5 * center.b - top.b - bottom.b - left.b - right.b).clamp(0, 255).toInt();
        
        result.setPixelRgba(x, y, newR, newG, newB, center.a);
      }
    }
    
    return result;
  }

  /// Adjust saturation
  img.Image _adjustSaturation(img.Image image, double factor) {
    final result = img.Image(width: image.width, height: image.height);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = pixel.r * 0.299 + pixel.g * 0.587 + pixel.b * 0.114;
        final newR = (gray + factor * (pixel.r - gray)).clamp(0, 255).toInt();
        final newG = (gray + factor * (pixel.g - gray)).clamp(0, 255).toInt();
        final newB = (gray + factor * (pixel.b - gray)).clamp(0, 255).toInt();
        result.setPixelRgba(x, y, newR, newG, newB, pixel.a);
      }
    }

    return result;
  }

  /// Sort corners: top-left, top-right, bottom-right, bottom-left
  List<Offset> _sortCorners(List<Offset> corners) {
    final sorted = List<Offset>.from(corners);
    sorted.sort((a, b) => (a.dy + a.dx).compareTo(b.dy + b.dx));

    final topLeft = sorted[0];
    final bottomRight = sorted[3];

    sorted.sort((a, b) => (a.dy - a.dx).compareTo(b.dy - b.dx));
    final topRight = sorted[0];
    final bottomLeft = sorted[3];

    return [topLeft, topRight, bottomRight, bottomLeft];
  }
}
