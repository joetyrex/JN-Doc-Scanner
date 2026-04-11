/// Scanned Document entity
class ScannedDocument {
  final String id;
  final String name;
  final String filePath;
  final String? thumbnailPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int pageCount;
  final List<String> pagePaths;
  final DocumentFilter appliedFilter;
  final bool isFavorite;
  final String? folderId;

  const ScannedDocument({
    required this.id,
    required this.name,
    required this.filePath,
    this.thumbnailPath,
    required this.createdAt,
    required this.updatedAt,
    this.pageCount = 1,
    this.pagePaths = const [],
    this.appliedFilter = DocumentFilter.original,
    this.isFavorite = false,
    this.folderId,
  });

  ScannedDocument copyWith({
    String? id,
    String? name,
    String? filePath,
    String? thumbnailPath,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? pageCount,
    List<String>? pagePaths,
    DocumentFilter? appliedFilter,
    bool? isFavorite,
    String? folderId,
  }) {
    return ScannedDocument(
      id: id ?? this.id,
      name: name ?? this.name,
      filePath: filePath ?? this.filePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pageCount: pageCount ?? this.pageCount,
      pagePaths: pagePaths ?? this.pagePaths,
      appliedFilter: appliedFilter ?? this.appliedFilter,
      isFavorite: isFavorite ?? this.isFavorite,
      folderId: folderId ?? this.folderId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'filePath': filePath,
      'thumbnailPath': thumbnailPath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'pageCount': pageCount,
      'pagePaths': pagePaths.join(','),
      'appliedFilter': appliedFilter.name,
      'isFavorite': isFavorite ? 1 : 0,
      'folderId': folderId,
    };
  }

  factory ScannedDocument.fromMap(Map<String, dynamic> map) {
    return ScannedDocument(
      id: map['id'] as String,
      name: map['name'] as String,
      filePath: map['filePath'] as String,
      thumbnailPath: map['thumbnailPath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      pageCount: map['pageCount'] as int,
      pagePaths: (map['pagePaths'] as String?)?.split(',').where((s) => s.isNotEmpty).toList() ?? [],
      appliedFilter: DocumentFilter.values.byName(map['appliedFilter'] as String? ?? 'original'),
      isFavorite: (map['isFavorite'] as int) == 1,
      folderId: map['folderId'] as String?,
    );
  }

  @override
  String toString() {
    return 'ScannedDocument(id: $id, name: $name, pageCount: $pageCount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScannedDocument && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Document Filter enum
enum DocumentFilter {
  original,
  autoEnhance,
  blackAndWhite,
  grayscale,
  magicColor,
}

/// Document Folder entity
class DocumentFolder {
  final String id;
  final String name;
  final String? iconPath;
  final DateTime createdAt;
  final int documentCount;

  const DocumentFolder({
    required this.id,
    required this.name,
    this.iconPath,
    required this.createdAt,
    this.documentCount = 0,
  });

  DocumentFolder copyWith({
    String? id,
    String? name,
    String? iconPath,
    DateTime? createdAt,
    int? documentCount,
  }) {
    return DocumentFolder(
      id: id ?? this.id,
      name: name ?? this.name,
      iconPath: iconPath ?? this.iconPath,
      createdAt: createdAt ?? this.createdAt,
      documentCount: documentCount ?? this.documentCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconPath': iconPath,
      'createdAt': createdAt.toIso8601String(),
      'documentCount': documentCount,
    };
  }

  factory DocumentFolder.fromMap(Map<String, dynamic> map) {
    return DocumentFolder(
      id: map['id'] as String,
      name: map['name'] as String,
      iconPath: map['iconPath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      documentCount: map['documentCount'] as int? ?? 0,
    );
  }
}

/// OCR Result entity
class OcrResult {
  final String extractedText;
  final String sourceDocumentId;
  final DateTime createdAt;
  final double confidence;

  const OcrResult({
    required this.extractedText,
    required this.sourceDocumentId,
    required this.createdAt,
    this.confidence = 0.0,
  });

  OcrResult copyWith({
    String? extractedText,
    String? sourceDocumentId,
    DateTime? createdAt,
    double? confidence,
  }) {
    return OcrResult(
      extractedText: extractedText ?? this.extractedText,
      sourceDocumentId: sourceDocumentId ?? this.sourceDocumentId,
      createdAt: createdAt ?? this.createdAt,
      confidence: confidence ?? this.confidence,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'extractedText': extractedText,
      'sourceDocumentId': sourceDocumentId,
      'createdAt': createdAt.toIso8601String(),
      'confidence': confidence,
    };
  }

  factory OcrResult.fromMap(Map<String, dynamic> map) {
    return OcrResult(
      extractedText: map['extractedText'] as String,
      sourceDocumentId: map['sourceDocumentId'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      confidence: map['confidence'] as double? ?? 0.0,
    );
  }
}
