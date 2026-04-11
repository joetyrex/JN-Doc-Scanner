import '../../domain/entities/scanned_document.dart';
import '../../domain/repositories/repositories.dart';

/// Base use case class
abstract class UseCase<Type, Params> {
  Future<Type> call(Params params);
}

/// No parameters use case
class NoParams {
  const NoParams();
}

// ============ Document Use Cases ============

/// Get all documents use case
class GetAllDocumentsUseCase implements UseCase<List<ScannedDocument>, NoParams> {
  final DocumentRepository repository;

  GetAllDocumentsUseCase(this.repository);

  @override
  Future<List<ScannedDocument>> call(NoParams params) {
    return repository.getAllDocuments();
  }
}

/// Get document by ID use case
class GetDocumentByIdUseCase implements UseCase<ScannedDocument?, String> {
  final DocumentRepository repository;

  GetDocumentByIdUseCase(this.repository);

  @override
  Future<ScannedDocument?> call(String params) {
    return repository.getDocumentById(params);
  }
}

/// Save document use case
class SaveDocumentUseCase implements UseCase<ScannedDocument, ScannedDocument> {
  final DocumentRepository repository;

  SaveDocumentUseCase(this.repository);

  @override
  Future<ScannedDocument> call(ScannedDocument params) {
    return repository.saveDocument(params);
  }
}

/// Delete document use case
class DeleteDocumentUseCase implements UseCase<void, String> {
  final DocumentRepository repository;

  DeleteDocumentUseCase(this.repository);

  @override
  Future<void> call(String params) {
    return repository.deleteDocument(params);
  }
}

/// Update document use case
class UpdateDocumentUseCase implements UseCase<void, ScannedDocument> {
  final DocumentRepository repository;

  UpdateDocumentUseCase(this.repository);

  @override
  Future<void> call(ScannedDocument params) {
    return repository.updateDocument(params);
  }
}

/// Search documents use case
class SearchDocumentsUseCase implements UseCase<List<ScannedDocument>, String> {
  final DocumentRepository repository;

  SearchDocumentsUseCase(this.repository);

  @override
  Future<List<ScannedDocument>> call(String params) {
    return repository.searchDocuments(params);
  }
}

/// Toggle favorite use case
class ToggleFavoriteUseCase implements UseCase<void, String> {
  final DocumentRepository repository;

  ToggleFavoriteUseCase(this.repository);

  @override
  Future<void> call(String params) {
    return repository.toggleFavorite(params);
  }
}

/// Get favorite documents use case
class GetFavoriteDocumentsUseCase implements UseCase<List<ScannedDocument>, NoParams> {
  final DocumentRepository repository;

  GetFavoriteDocumentsUseCase(this.repository);

  @override
  Future<List<ScannedDocument>> call(NoParams params) {
    return repository.getFavoriteDocuments();
  }
}
