import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/scanned_document.dart';
import '../../domain/usecases/document_usecases.dart';
import '../../config/dependency_injection.dart';

/// Provider for document list state
final documentListProvider = StateNotifierProvider<DocumentListNotifier, AsyncValue<List<ScannedDocument>>>((ref) {
  final getAllDocuments = ref.watch(getAllDocumentsUseCaseProvider);
  final toggleFavorite = ref.watch(toggleFavoriteUseCaseProvider);
  final deleteDocument = ref.watch(deleteDocumentUseCaseProvider);
  return DocumentListNotifier(
    getAllDocuments: getAllDocuments,
    toggleFavorite: toggleFavorite,
    deleteDocument: deleteDocument,
  );
});

class DocumentListNotifier extends StateNotifier<AsyncValue<List<ScannedDocument>>> {
  final GetAllDocumentsUseCase getAllDocuments;
  final ToggleFavoriteUseCase toggleFavorite;
  final DeleteDocumentUseCase deleteDocument;

  DocumentListNotifier({
    required this.getAllDocuments,
    required this.toggleFavorite,
    required this.deleteDocument,
  }) : super(const AsyncValue.loading()) {
    loadDocuments();
  }

  Future<void> loadDocuments() async {
    try {
      state = const AsyncValue.loading();
      final documents = await getAllDocuments(const NoParams());
      state = AsyncValue.data(documents);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> toggleDocumentFavorite(String id) async {
    try {
      await toggleFavorite(id);
      await loadDocuments();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteDocumentById(String id) async {
    try {
      await deleteDocument(id);
      await loadDocuments();
    } catch (e) {
      rethrow;
    }
  }
}

/// Provider for currently selected document
final selectedDocumentProvider = StateNotifierProvider<SelectedDocumentNotifier, ScannedDocument?>((ref) {
  return SelectedDocumentNotifier();
});

class SelectedDocumentNotifier extends StateNotifier<ScannedDocument?> {
  SelectedDocumentNotifier() : super(null);

  void selectDocument(ScannedDocument? document) {
    state = document;
  }

  void clearSelection() {
    state = null;
  }
}

/// Provider for app theme mode
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);

  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  void setTheme(ThemeMode mode) {
    state = mode;
  }
}

/// Provider for search query
final searchQueryProvider = StateNotifierProvider<SearchQueryNotifier, String>((ref) {
  return SearchQueryNotifier();
});

class SearchQueryNotifier extends StateNotifier<String> {
  SearchQueryNotifier() : super('');

  void updateQuery(String query) {
    state = query;
  }

  void clearQuery() {
    state = '';
  }
}

/// Provider for scanned images (during scanning session)
final scannedImagesProvider = StateNotifierProvider<ScannedImagesNotifier, List<String>>((ref) {
  return ScannedImagesNotifier();
});

class ScannedImagesNotifier extends StateNotifier<List<String>> {
  ScannedImagesNotifier() : super([]);

  void addImage(String imagePath) {
    state = [...state, imagePath];
  }

  void removeImage(int index) {
    final newList = List<String>.from(state);
    newList.removeAt(index);
    state = newList;
  }

  void reorderImages(int oldIndex, int newIndex) {
    final newList = List<String>.from(state);
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = newList.removeAt(oldIndex);
    newList.insert(newIndex, item);
    state = newList;
  }

  void clearImages() {
    state = [];
  }

  int get imageCount => state.length;
}

/// Provider for selected filter
final selectedFilterProvider = StateProvider<DocumentFilter>((ref) {
  return DocumentFilter.original;
});

/// Provider for loading state
final isLoadingProvider = StateProvider<bool>((ref) {
  return false;
});
