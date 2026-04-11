import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../domain/entities/scanned_document.dart';
import '../../../../domain/repositories/repositories.dart';
import '../../../../config/dependency_injection.dart';
import '../../../../presentation/providers/app_providers.dart';

enum PdfQuality { low, medium, high }

class PdfPreviewScreen extends ConsumerStatefulWidget {
  final List<String> imagePaths;

  const PdfPreviewScreen({super.key, required this.imagePaths});

  @override
  ConsumerState<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends ConsumerState<PdfPreviewScreen> {
  final _uuid = const Uuid();
  bool _isGenerating = false;
  PdfQuality _selectedQuality = PdfQuality.medium;
  String? _generatedPdfPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Preview'),
        actions: [
          PopupMenuButton<PdfQuality>(
            icon: const Icon(Icons.settings),
            onSelected: (quality) {
              setState(() {
                _selectedQuality = quality;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: PdfQuality.low,
                child: Text('Low Quality (Smaller Size)'),
              ),
              const PopupMenuItem(
                value: PdfQuality.medium,
                child: Text('Medium Quality (Balanced)'),
              ),
              const PopupMenuItem(
                value: PdfQuality.high,
                child: Text('High Quality (Larger Size)'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isGenerating ? null : _generateAndSavePdf,
          ),
        ],
      ),
      body: Column(
        children: [
          // Image pages preview
          Expanded(
            child: PageView.builder(
              itemCount: widget.imagePaths.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: PhotoView(
                    imageProvider: FileImage(File(widget.imagePaths[index])),
                    minScale: PhotoViewComputedScale.contained,
                    maxScale: PhotoViewComputedScale.covered * 2,
                  ),
                );
              },
            ),
          ),
          
          // Page thumbnails
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.imagePaths.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 60,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.file(
                      File(widget.imagePaths[index]),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Quality selector
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _QualityChip(
                  label: 'Low',
                  isSelected: _selectedQuality == PdfQuality.low,
                  onTap: () => setState(() => _selectedQuality = PdfQuality.low),
                ),
                _QualityChip(
                  label: 'Medium',
                  isSelected: _selectedQuality == PdfQuality.medium,
                  onTap: () => setState(() => _selectedQuality = PdfQuality.medium),
                ),
                _QualityChip(
                  label: 'High',
                  isSelected: _selectedQuality == PdfQuality.high,
                  onTap: () => setState(() => _selectedQuality = PdfQuality.high),
                ),
              ],
            ),
          ),
          
          // Generate button
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateAndSharePdf,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf),
              label: Text(_isGenerating ? 'Generating...' : 'Generate PDF'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getQualityValue(PdfQuality quality) {
    switch (quality) {
      case PdfQuality.low:
        return 0.5;
      case PdfQuality.medium:
        return 0.75;
      case PdfQuality.high:
        return 0.9;
    }
  }

  Future<void> _generateAndSavePdf() async {
    if (_isGenerating) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      final pdfRepository = ref.read(pdfRepositoryProvider);
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/doc_${_uuid.v4()}.pdf';

      await pdfRepository.generatePdf(
        imagePaths: widget.imagePaths,
        outputPath: outputPath,
        quality: _getQualityValue(_selectedQuality),
      );

      setState(() {
        _generatedPdfPath = outputPath;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF generated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e')),
        );
      }
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<void> _generateAndSharePdf() async {
    if (_isGenerating) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      final pdfRepository = ref.read(pdfRepositoryProvider);
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/doc_${_uuid.v4()}.pdf';

      await pdfRepository.generatePdf(
        imagePaths: widget.imagePaths,
        outputPath: outputPath,
        quality: _getQualityValue(_selectedQuality),
      );

      // Share the PDF
      await Share.shareXFiles(
        [XFile(outputPath)],
        subject: 'Scanned Document',
        text: 'Please find the scanned document attached.',
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e')),
        );
      }
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }
}

class _QualityChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _QualityChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
