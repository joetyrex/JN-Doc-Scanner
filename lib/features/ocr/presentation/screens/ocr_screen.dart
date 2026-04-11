import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../domain/repositories/repositories.dart';
import '../../../../config/dependency_injection.dart';

class OcrScreen extends ConsumerStatefulWidget {
  final String imagePath;

  const OcrScreen({super.key, required this.imagePath});

  @override
  ConsumerState<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends ConsumerState<OcrScreen> {
  bool _isProcessing = false;
  String? _extractedText;
  double? _confidence;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OCR - Text Recognition'),
        actions: [
          if (_extractedText != null)
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: _copyText,
            ),
          if (_extractedText != null)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _shareText,
            ),
        ],
      ),
      body: Column(
        children: [
          // Image preview
          Container(
            height: 200,
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.contain,
              ),
            ),
          ),
          
          const Divider(),
          
          // OCR result
          Expanded(
            child: _isProcessing
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Extracting text...'),
                      ],
                    ),
                  )
                : _extractedText != null
                    ? Column(
                        children: [
                          if (_confidence != null)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: LinearProgressIndicator(
                                value: _confidence! / 100,
                                backgroundColor: Colors.grey[200],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _getConfidenceColor(_confidence!),
                                ),
                              ),
                            ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: SelectableText(
                                _extractedText!,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: ElevatedButton.icon(
                          onPressed: _performOcr,
                          icon: const Icon(Icons.text_fields),
                          label: const Text('Extract Text'),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _performOcr() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final ocrRepository = ref.read(ocrRepositoryProvider);
      final result = await ocrRepository.extractTextFromImage(widget.imagePath);

      setState(() {
        _extractedText = result.extractedText;
        _confidence = result.confidence * 100;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error performing OCR: $e')),
        );
      }
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _copyText() async {
    if (_extractedText != null) {
      await Clipboard.setData(ClipboardData(text: _extractedText!));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Text copied to clipboard')),
        );
      }
    }
  }

  Future<void> _shareText() async {
    if (_extractedText != null) {
      await Share.share(_extractedText!);
    }
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 80) return Colors.green;
    if (confidence >= 60) return Colors.orange;
    return Colors.red;
  }
}
