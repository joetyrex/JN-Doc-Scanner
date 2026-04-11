/// Dependency injection configuration using Riverpod providers
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:camera/camera.dart';

import '../core/constants.dart';
import '../data/local_db/database_helper.dart';
import '../data/repositories/document_repository_impl.dart';
import '../data/repositories/folder_repository_impl.dart';
import '../data/repositories/ocr_repository_impl.dart';
import '../data/repositories/image_processing_repository_impl.dart';
import '../data/repositories/pdf_repository_impl.dart';
import '../domain/repositories/repositories.dart';
import '../domain/usecases/document_usecases.dart';
import '../presentation/providers/app_providers.dart';

// ============ Database Provider ============

final databaseProvider = FutureProvider<Database>((ref) async {
  final databasesPath = await getDatabasesPath();
  final dbPath = path.join(databasesPath, AppConstants.databaseName);
  return await openDatabase(
    dbPath,
    version: AppConstants.databaseVersion,
    onCreate: DatabaseHelper.create,
    onUpgrade: DatabaseHelper.onUpgrade,
  );
});

// ============ Repository Providers ============

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DocumentRepositoryImpl(
    database: database.valueOrNull,
  );
});

final folderRepositoryProvider = Provider<FolderRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return FolderRepositoryImpl(
    database: database.valueOrNull,
  );
});

final ocrRepositoryProvider = Provider<OcrRepository>((ref) {
  return OcrRepositoryImpl();
});

final imageProcessingRepositoryProvider = Provider<ImageProcessingRepository>((ref) {
  return ImageProcessingRepositoryImpl();
});

final pdfRepositoryProvider = Provider<PdfRepository>((ref) {
  return PdfRepositoryImpl();
});

// ============ Use Case Providers ============

final getAllDocumentsUseCaseProvider = Provider<GetAllDocumentsUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return GetAllDocumentsUseCase(repository);
});

final getDocumentByIdUseCaseProvider = Provider<GetDocumentByIdUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return GetDocumentByIdUseCase(repository);
});

final saveDocumentUseCaseProvider = Provider<SaveDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return SaveDocumentUseCase(repository);
});

final deleteDocumentUseCaseProvider = Provider<DeleteDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return DeleteDocumentUseCase(repository);
});

final updateDocumentUseCaseProvider = Provider<UpdateDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return UpdateDocumentUseCase(repository);
});

final searchDocumentsUseCaseProvider = Provider<SearchDocumentsUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return SearchDocumentsUseCase(repository);
});

final toggleFavoriteUseCaseProvider = Provider<ToggleFavoriteUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return ToggleFavoriteUseCase(repository);
});

final getFavoriteDocumentsUseCaseProvider = Provider<GetFavoriteDocumentsUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return GetFavoriteDocumentsUseCase(repository);
});

// ============ Camera Provider ============

final cameraControllerProvider = StateNotifierProvider<CameraControllerNotifier, CameraController?>((ref) {
  return CameraControllerNotifier();
});

class CameraControllerNotifier extends StateNotifier<CameraController?> {
  CameraControllerNotifier() : super(null);

  Future<void> initialize(CameraDescription camera) async {
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await controller.initialize();
    state = controller;
  }

  Future<void> dispose() async {
    await state?.dispose();
    state = null;
  }
}

// ============ Storage Path Provider ============

final storagePathProvider = FutureProvider<String>((ref) async {
  final directory = await getApplicationDocumentsDirectory();
  return directory.path;
});
