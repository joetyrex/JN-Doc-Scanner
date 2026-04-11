import '../../domain/entities/scanned_document.dart';
import '../../domain/repositories/repositories.dart';

/// Apply filter use case
class ApplyFilterUseCase implements UseCase<String, ApplyFilterParams> {
  final ImageProcessingRepository repository;

  ApplyFilterUseCase(this.repository);

  @override
  Future<String> call(ApplyFilterParams params) {
    return repository.applyFilter(params.imagePath, params.filter);
  }
}

class ApplyFilterParams {
  final String imagePath;
  final DocumentFilter filter;

  ApplyFilterParams({required this.imagePath, required this.filter});
}

/// Generate thumbnail use case
class GenerateThumbnailUseCase implements UseCase<String, GenerateThumbnailParams> {
  final ImageProcessingRepository repository;

  GenerateThumbnailUseCase(this.repository);

  @override
  Future<String> call(GenerateThumbnailParams params) {
    return repository.generateThumbnail(params.imagePath, size: params.size);
  }
}

class GenerateThumbnailParams {
  final String imagePath;
  final int size;

  GenerateThumbnailParams({required this.imagePath, this.size = 200});
}

/// Base UseCase class for image processing
abstract class UseCase<Type, Params> {
  Future<Type> call(Params params);
}
