/// Custom exceptions for the application
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException({
    this.message = 'An unknown error occurred',
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() {
    if (code != null) {
      return '[$code] $message';
    }
    return message;
  }
}

/// Camera-related exceptions
class CameraException extends AppException {
  CameraException([String message = 'Failed to initialize camera'])
      : super(message: message);
}

/// Image processing exceptions
class ImageProcessingException extends AppException {
  ImageProcessingException([String message = 'Failed to process image'])
      : super(message: message);
}

/// PDF generation exceptions
class PdfGenerationException extends AppException {
  PdfGenerationException([String message = 'Failed to generate PDF'])
      : super(message: message);
}

/// Storage exceptions
class StorageException extends AppException {
  StorageException([String message = 'Storage operation failed'])
      : super(message: message);
}

/// OCR exceptions
class OcrException extends AppException {
  OcrException([String message = 'OCR operation failed'])
      : super(message: message);
}

/// Permission exceptions
class PermissionException extends AppException {
  PermissionException([String message = 'Required permission denied'])
      : super(message: message);
}
