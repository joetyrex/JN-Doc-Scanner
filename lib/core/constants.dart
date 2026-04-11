/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'DocScanner';
  static const String appVersion = '1.0.0';
  
  // Database
  static const String databaseName = 'doc_scanner.db';
  static const int databaseVersion = 1;
  
  // Storage
  static const String documentsFolder = 'scanned_documents';
  static const String tempFolder = 'temp';
  static const String thumbnailsFolder = 'thumbnails';
  
  // Image Processing
  static const int maxImageWidth = 4096;
  static const int maxImageHeight = 4096;
  static const int thumbnailSize = 200;
  static const double defaultQuality = 0.85;
  
  // PDF
  static const double pdfQualityLow = 0.5;
  static const double pdfQualityMedium = 0.75;
  static const double pdfQualityHigh = 0.9;
  
  // Camera
  static const double initialZoomLevel = 1.0;
  static const Duration cameraInitializationTimeout = Duration(seconds: 10);
  
  // OCR
  static const int ocrMaxImageSize = 3000;
  
  // UI
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 12.0;
  static const double cardBorderRadius = 16.0;
  
  // Animation
  static const int defaultAnimationDuration = 300;
  static const int fastAnimationDuration = 200;
  static const int slowAnimationDuration = 500;
  
  // File Extensions
  static const String pdfExtension = '.pdf';
  static const String jpgExtension = '.jpg';
  static const String pngExtension = '.png';
}
