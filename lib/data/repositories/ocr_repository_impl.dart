import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/scanned_document.dart';
import '../../domain/repositories/repositories.dart';
import '../../core/exceptions.dart';

/// Implementation of OcrRepository using Google ML Kit (offline)
class OcrRepositoryImpl implements OcrRepository {
  static const _uuid = Uuid();
  final TextRecognizer _textRecognizer = TextRecognizer();

  @override
  Future<OcrResult> extractTextFromImage(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw OcrException('Image file not found: $imagePath');
      }

      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      final extractedText = recognizedText.text;
      double confidence = 0.0;

      // Calculate average confidence
      int totalBlocks = 0;
      double totalConfidence = 0.0;

      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          totalConfidence += line.confidence ?? 0.0;
          totalBlocks++;
        }
      }

      if (totalBlocks > 0) {
        confidence = totalConfidence / totalBlocks;
      }

      return OcrResult(
        extractedText: extractedText,
        sourceDocumentId: '',
        createdAt: DateTime.now(),
        confidence: confidence,
      );
    } catch (e) {
      throw OcrException('Failed to extract text: $e');
    }
  }

  @override
  Future<List<OcrResult>> extractTextFromDocument(String documentId) async {
    try {
      // This would be implemented to extract text from all pages
      // For now, return empty list
      return [];
    } catch (e) {
      throw OcrException('Failed to extract text from document: $e');
    }
  }

  @override
  Future<void> saveOcrResult(OcrResult result) async {
    try {
      // Save to local database
      // This would be implemented with SQLite
    } catch (e) {
      throw OcrException('Failed to save OCR result: $e');
    }
  }

  @override
  Future<OcrResult?> getOcrResultForDocument(String documentId) async {
    try {
      // Retrieve from local database
      // This would be implemented with SQLite
      return null;
    } catch (e) {
      throw OcrException('Failed to get OCR result: $e');
    }
  }

  /// Dispose the text recognizer
  Future<void> dispose() async {
    await _textRecognizer.close();
  }
}
