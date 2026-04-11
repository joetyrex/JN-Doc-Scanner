import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../domain/entities/scanned_document.dart';
import '../../../../domain/usecases/document_usecases.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../config/dependency_injection.dart';
import '../widgets/document_card.dart';
import '../widgets/empty_state.dart';
import '../../../scanner/presentation/screens/camera_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _uuid = const Uuid();

  @override
  Widget build(BuildContext context) {
    final documentState = ref.watch(documentListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DocScanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context),
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
        ],
      ),
      body: documentState.when(
        data: (documents) {
          if (documents.isEmpty) {
            return const EmptyState(
              icon: Icons.document_scanner_outlined,
              title: 'No Documents Yet',
              subtitle: 'Tap the + button to start scanning',
            ).animate().fadeIn().slideY(begin: 0.2, end: 0);
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(documentListProvider.notifier).loadDocuments(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: documents.length,
              itemBuilder: (context, index) {
                final document = documents[index];
                return DocumentCard(
                  document: document,
                  onTap: () => _openDocument(context, document),
                  onFavorite: () => _toggleFavorite(document.id),
                  onDelete: () => _deleteDocument(document.id),
                  onShare: () => _shareDocument(context, document),
                ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: -0.1, end: 0);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.read(documentListProvider.notifier).loadDocuments(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startScanning(context),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Scan'),
      ).animate().scale(),
    );
  }

  void _showSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: _DocumentSearchDelegate(ref),
    );
  }

  void _openDocument(BuildContext context, ScannedDocument document) {
    // Navigate to document viewer
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening: ${document.name}')),
    );
  }

  void _toggleFavorite(String id) {
    ref.read(documentListProvider.notifier).toggleDocumentFavorite(id);
  }

  void _deleteDocument(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: const Text('Are you sure you want to delete this document?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(documentListProvider.notifier).deleteDocumentById(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Document deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _shareDocument(BuildContext context, ScannedDocument document) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing: ${document.name}')),
    );
  }

  void _startScanning(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CameraScreen()),
    );
  }
}

/// Search delegate for document search
class _DocumentSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;

  _DocumentSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<List<ScannedDocument>>(
      future: ref.read(searchDocumentsUseCaseProvider).call(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final documents = snapshot.data ?? [];
        if (documents.isEmpty) {
          return const Center(child: Text('No documents found'));
        }
        return ListView.builder(
          itemCount: documents.length,
          itemBuilder: (context, index) {
            final document = documents[index];
            return ListTile(
              leading: const Icon(Icons.description),
              title: Text(document.name),
              subtitle: Text(document.createdAt.toString().split('.').first),
              onTap: () => close(context, document.id),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(child: Text('Start typing to search'));
  }
}
