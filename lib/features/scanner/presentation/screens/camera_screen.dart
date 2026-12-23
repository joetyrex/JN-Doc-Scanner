import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../presentation/providers/app_providers.dart';
import '../widgets/camera_controls.dart';
import '../widgets/document_detector_overlay.dart';
import '../../../editor/presentation/screens/editor_screen.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {

  static const MethodChannel _heicChannel =
      MethodChannel('com.scanner.doc_scanner/heic');

  final ImagePicker _imagePicker = ImagePicker();

  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];

  bool _isInitialized = false;
  bool _isTakingPicture = false;
  bool _isImporting = false;

  int _selectedCameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    } else if (
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused
    ) {
      _cameraController?.dispose();
      _cameraController = null;

      if (mounted) {
        setState(() => _isInitialized = false);
      }
    }
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        throw Exception('No camera available');
      }

      final oldController = _cameraController;
      _cameraController = null;
      await oldController?.dispose();

      final controller = CameraController(
        _cameras[_selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      _cameraController = controller;

      setState(() {
        _isInitialized = true;
      });

    } catch (e) {
      debugPrint('Camera initialization failed: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera error: $e')),
        );
      }
    }
  }

  Future<void> _openEditor(String imagePath) async {
    ref.read(scannedImagesProvider.notifier).addImage(imagePath);

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditorScreen(
          imagePaths: [imagePath],
        ),
      ),
    );
  }

  Future<void> _takePicture() async {
    final controller = _cameraController;

    if (controller == null ||
        !controller.value.isInitialized ||
        _isTakingPicture) {
      return;
    }

    setState(() => _isTakingPicture = true);

    try {
      final image = await controller.takePicture();
      await _openEditor(image.path);

    } catch (e) {
      debugPrint('Capture error: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }

    } finally {
      if (mounted) {
        setState(() => _isTakingPicture = false);
      }
    }
  }

  Future<void> _importFromGallery() async {
    if (_isImporting) return;

    setState(() => _isImporting = true);

    try {
      final XFile? selected = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
        requestFullMetadata: true,
      );

      if (selected == null) return;

      String imagePath = selected.path;

      final extension = selected.name
          .split('.')
          .last
          .toLowerCase();

      if (extension == 'heic' || extension == 'heif') {
        final String? convertedPath =
            await _heicChannel.invokeMethod<String>(
          'convertHeicToJpeg',
          {'path': imagePath},
        );

        if (convertedPath == null || convertedPath.isEmpty) {
          throw Exception('HEIC conversion returned no file');
        }

        imagePath = convertedPath;
      }

      final file = File(imagePath);

      if (!await file.exists()) {
        throw Exception('Selected image file not found');
      }

      await _openEditor(imagePath);

    } on PlatformException catch (e) {
      debugPrint('HEIC conversion error: ${e.message}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Image conversion failed: ${e.message}',
            ),
          ),
        );
      }

    } catch (e) {
      debugPrint('Gallery import error: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }

    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;

    _selectedCameraIndex =
        (_selectedCameraIndex + 1) % _cameras.length;

    setState(() => _isInitialized = false);

    await _initializeCamera();
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null) return;

    final nextMode = switch (_flashMode) {
      FlashMode.off => FlashMode.torch,
      FlashMode.torch => FlashMode.auto,
      FlashMode.auto => FlashMode.off,
      FlashMode.always => FlashMode.off,
    };

    try {
      await controller.setFlashMode(nextMode);

      if (mounted) {
        setState(() => _flashMode = nextMode);
      }

    } catch (e) {
      debugPrint('Flash error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _cameraController == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [

          Positioned.fill(
            child: CameraPreview(_cameraController!),
          ),

          const DocumentDetectorOverlay(),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 40,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.5),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),

                  Row(
                    children: [

                      IconButton(
                        icon: Icon(
                          _flashMode == FlashMode.off
                              ? Icons.flash_off
                              : _flashMode == FlashMode.torch
                                  ? Icons.flash_on
                                  : Icons.flash_auto,
                          color: Colors.white,
                        ),
                        onPressed: _toggleFlash,
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.flip_camera_ios,
                          color: Colors.white,
                        ),
                        onPressed: _switchCamera,
                      ),

                    ],
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 30,
                horizontal: 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.5),
                    Colors.transparent,
                  ],
                ),
              ),
              child: CameraControls(
                onCapture: _takePicture,
                onGallery: _importFromGallery,
              ),
            ),
          ),

          if (_isImporting)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),

        ],
      ),
    );
  }
}
