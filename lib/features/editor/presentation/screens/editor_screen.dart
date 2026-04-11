import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:uuid/uuid.dart';

import '../../../../domain/entities/scanned_document.dart';
import '../../../../domain/repositories/repositories.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../config/dependency_injection.dart';
import 'filter_screen.dart';
import '../../../pdf_viewer/presentation/screens/pdf_preview_screen.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final List<String> imagePaths;

  const EditorScreen({super.key, required this.imagePaths});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _uuid = const Uuid();
  int _currentIndex = 0;
  String? _processedImagePath;
  bool _isProcessing = false;
  DocumentFilter _currentFilter = DocumentFilter.original;

  @override
  Widget build(BuildContext context) {
    if (widget.imagePaths.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editor')),
        body: const Center(child: Text('No images to edit')),
      );
    }

    final currentImage = widget.imagePaths[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit (${_currentIndex + 1}/${widget.imagePaths.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isProcessing ? null : _saveDocument,
          ),
        ],
      ),
      body: Column(
        children: [
          // Image preview
          Expanded(
            child: _isProcessing
                ? const Center(child: CircularProgressIndicator())
                : _processedImagePath != null
                    ? PhotoView(
                        imageProvider: FileImage(File(_processedImagePath!)),
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.covered * 2,
                      )
                    : PhotoView(
                        imageProvider: FileImage(File(currentImage)),
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.covered * 2,
                      ),
          ),
          
          // Filter options
          Container(
            height: 120,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                const Text(
                  'Filters',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: [
                      _FilterOption(
                        filter: DocumentFilter.original,
                        label: 'Original',
                        isSelected: _currentFilter == DocumentFilter.original,
                        onTap: () => _applyFilter(DocumentFilter.original),
                      ),
                      _FilterOption(
                        filter: DocumentFilter.autoEnhance,
                        label: 'Auto',
                        isSelected: _currentFilter == DocumentFilter.autoEnhance,
                        onTap: () => _applyFilter(DocumentFilter.autoEnhance),
                      ),
                      _FilterOption(
                        filter: DocumentFilter.blackAndWhite,
                        label: 'B&W',
                        isSelected: _currentFilter == DocumentFilter.blackAndWhite,
                        onTap: () => _applyFilter(DocumentFilter.blackAndWhite),
                      ),
                      _FilterOption(
                        filter: DocumentFilter.grayscale,
                        label: 'Grayscale',
                        isSelected: _currentFilter == DocumentFilter.grayscale,
                        onTap: () => _applyFilter(DocumentFilter.grayscale),
                      ),
                      _FilterOption(
                        filter: DocumentFilter.magicColor,
                        label: 'Magic',
                        isSelected: _currentFilter == DocumentFilter.magicColor,
                        onTap: () => _applyFilter(DocumentFilter.magicColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom actions
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(
                  icon: Icons.crop,
                  label: 'Crop',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Crop feature coming soon')),
                    );
                  },
                ),
                _ActionButton(
                  icon: Icons.rotate_left,
                  label: 'Rotate',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Rotate feature coming soon')),
                    );
                  },
                ),
                _ActionButton(
                  icon: Icons.picture_as_pdf,
                  label: 'PDF',
                  onPressed: _generatePdf,
                ),
                _ActionButton(
                  icon: Icons.text_fields,
                  label: 'OCR',
                  onPressed: _performOcr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _applyFilter(DocumentFilter filter) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _currentFilter = filter;
    });

    try {
      final imageProcessingRepo = ref.read(imageProcessingRepositoryProvider);
      final currentImage = widget.imagePaths[_currentIndex];
      
      final processedPath = await imageProcessingRepo.applyFilter(currentImage, filter);
      
      setState(() {
        _processedImagePath = processedPath;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error applying filter: $e')),
        );
      }
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _saveDocument() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final imagePaths = _processedImagePath != null 
          ? [_processedImagePath!] 
          : widget.imagePaths;

      final document = ScannedDocument(
        id: _uuid.v4(),
        name: 'Document_${DateTime.now().millisecondsSinceEpoch}',
        filePath: imagePaths.first,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        pageCount: imagePaths.length,
        pagePaths: imagePaths,
        appliedFilter: _currentFilter,
      );

      final documentRepo = ref.read(documentRepositoryProvider);
      await documentRepo.saveDocument(document);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document saved successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving document: $e')),
        );
      }
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _generatePdf() async {
    // Navigate to PDF preview
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfPreviewScreen(
          imagePaths: _processedImagePath != null 
              ? [_processedImagePath!] 
              : widget.imagePaths,
        ),
      ),
    );
  }

  Future<void> _performOcr() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('OCR feature coming soon')),
    );
  }
}

class _FilterOption extends StatelessWidget {
  final DocumentFilter filter;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterOption({
    required this.filter,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).dividerColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Center(
                child: Icon(
                  _getFilterIcon(filter),
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).iconTheme.color,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFilterIcon(DocumentFilter filter) {
    switch (filter) {
      case DocumentFilter.original:
        return Icons.image;
      case DocumentFilter.autoEnhance:
        return Icons.auto_awesome;
      case DocumentFilter.blackAndWhite:
        return Icons.looks_one;
      case DocumentFilter.grayscale:
        return Icons.filter_b_and_w;
      case DocumentFilter.magicColor:
        return Icons.color_lens;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
