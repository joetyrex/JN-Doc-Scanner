import 'package:flutter/material.dart';
import '../../domain/entities/scanned_document.dart';

/// Abstract repository interface for document operations
abstract class DocumentRepository {
  Future<List<ScannedDocument>> getAllDocuments();
  Future<ScannedDocument?> getDocumentById(String id);
  Future<ScannedDocument> saveDocument(ScannedDocument document);
  Future<void> deleteDocument(String id);
  Future<void> updateDocument(ScannedDocument document);
  Future<List<ScannedDocument>> searchDocuments(String query);
  Future<void> toggleFavorite(String id);
  Future<List<ScannedDocument>> getFavoriteDocuments();
  Future<void> moveDocumentToFolder(String documentId, String? folderId);
}

/// Abstract repository interface for folder operations
abstract class FolderRepository {
  Future<List<DocumentFolder>> getAllFolders();
  Future<DocumentFolder?> getFolderById(String id);
  Future<DocumentFolder> saveFolder(DocumentFolder folder);
  Future<void> deleteFolder(String id);
  Future<void> updateFolder(DocumentFolder folder);
  Future<List<ScannedDocument>> getDocumentsInFolder(String folderId);
}

/// Abstract repository interface for OCR operations
abstract class OcrRepository {
  Future<OcrResult> extractTextFromImage(String imagePath);
  Future<List<OcrResult>> extractTextFromDocument(String documentId);
  Future<void> saveOcrResult(OcrResult result);
  Future<OcrResult?> getOcrResultForDocument(String documentId);
}

/// Abstract repository interface for image processing
abstract class ImageProcessingRepository {
  Future<String> applyFilter(String imagePath, DocumentFilter filter);
  Future<String> detectEdges(String imagePath);
  Future<String> applyPerspectiveCorrection(
    String imagePath,
    List<Offset> corners,
  );
  Future<String> generateThumbnail(String imagePath, {int size = 200});
  Future<String> enhanceImage(String imagePath);
}

/// Abstract repository interface for PDF operations
abstract class PdfRepository {
  Future<String> generatePdf({
    required List<String> imagePaths,
    required String outputPath,
    double quality = 0.75,
  });
  Future<List<String>> extractImagesFromPdf(String pdfPath);
  Future<int> getPageCount(String pdfPath);
  Future<void> addPageToPdf({
    required String pdfPath,
    required String imagePath,
    int position = -1,
  });
  Future<void> removePageFromPdf(String pdfPath, int pageIndex);
  Future<void> reorderPagesInPdf(String pdfPath, List<int> newOrder);
}
