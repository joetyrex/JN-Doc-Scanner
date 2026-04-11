import 'package:sqflite/sqflite.dart';

/// Database helper for creating and managing SQLite database
class DatabaseHelper {
  DatabaseHelper._();

  // Table names
  static const String tableDocuments = 'documents';
  static const String tableFolders = 'folders';
  static const String tableOcrResults = 'ocr_results';

  // Column names for documents
  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnFilePath = 'filePath';
  static const String columnThumbnailPath = 'thumbnailPath';
  static const String columnCreatedAt = 'createdAt';
  static const String columnUpdatedAt = 'updatedAt';
  static const String columnPageCount = 'pageCount';
  static const String columnPagePaths = 'pagePaths';
  static const String columnAppliedFilter = 'appliedFilter';
  static const String columnIsFavorite = 'isFavorite';
  static const String columnFolderId = 'folderId';

  // Column names for folders
  static const String columnFolderIconPath = 'iconPath';
  static const String columnDocumentCount = 'documentCount';

  // Column names for OCR results
  static const String columnExtractedText = 'extractedText';
  static const String columnSourceDocumentId = 'sourceDocumentId';
  static const String columnConfidence = 'confidence';

  /// Create database tables
  static Future<void> create(Database db, int version) async {
    // Create documents table
    await db.execute('''
      CREATE TABLE $tableDocuments (
        $columnId TEXT PRIMARY KEY,
        $columnName TEXT NOT NULL,
        $columnFilePath TEXT NOT NULL,
        $columnThumbnailPath TEXT,
        $columnCreatedAt TEXT NOT NULL,
        $columnUpdatedAt TEXT NOT NULL,
        $columnPageCount INTEGER NOT NULL DEFAULT 1,
        $columnPagePaths TEXT NOT NULL DEFAULT '',
        $columnAppliedFilter TEXT NOT NULL DEFAULT 'original',
        $columnIsFavorite INTEGER NOT NULL DEFAULT 0,
        $columnFolderId TEXT
      )
    ''');

    // Create folders table
    await db.execute('''
      CREATE TABLE $tableFolders (
        $columnId TEXT PRIMARY KEY,
        $columnName TEXT NOT NULL,
        $columnFolderIconPath TEXT,
        $columnCreatedAt TEXT NOT NULL,
        $columnDocumentCount INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create OCR results table
    await db.execute('''
      CREATE TABLE $tableOcrResults (
        $columnId TEXT PRIMARY KEY,
        $columnExtractedText TEXT NOT NULL,
        $columnSourceDocumentId TEXT NOT NULL,
        $columnCreatedAt TEXT NOT NULL,
        $columnConfidence REAL NOT NULL DEFAULT 0.0,
        FOREIGN KEY ($columnSourceDocumentId) REFERENCES $tableDocuments($columnId) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better query performance
    await db.execute(
      'CREATE INDEX idx_documents_folderId ON $tableDocuments($columnFolderId)',
    );
    await db.execute(
      'CREATE INDEX idx_documents_isFavorite ON $tableDocuments($columnIsFavorite)',
    );
    await db.execute(
      'CREATE INDEX idx_ocr_sourceDocumentId ON $tableOcrResults($columnSourceDocumentId)',
    );
  }

  /// Upgrade database tables
  static Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle future migrations here
    if (oldVersion < newVersion) {
      // Migration logic
    }
  }
}
