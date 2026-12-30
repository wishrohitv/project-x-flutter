import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../data/networks/upload_file.dart';
import '../../media/media_picker.dart';

/// Opens a full-screen webcam preview and returns the photo, or null.
/// Works on web through the browser camera API.
Future<UploadFile?> capturePhotoWithCamera(BuildContext context) async {
  final List<CameraDescription> cameras;
  try {
    cameras = await availableCameras();
  } on CameraException catch (error) {
    if (context.mounted) _showError(context, error.description);
    return null;
  }
  if (!context.mounted) return null;
  if (cameras.isEmpty) {
    _showError(context, 'No camera found on this device.');
    return null;
  }
  return showDialog<UploadFile>(
    context: context,
    builder: (_) => Dialog.fullscreen(child: _CameraScreen(camera: cameras.first)),
  );
}

void _showError(BuildContext context, String? message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message ?? "Couldn't open the camera.")),
  );
}

class _CameraScreen extends StatefulWidget {
  const _CameraScreen({required this.camera});

  final CameraDescription camera;

  @override
  State<_CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<_CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Future<void>? _initializing;
  String? _error;
  UploadFile? _photo;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _start();
    }
  }

  void _start() {
    final controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    _controller = controller;
    _initializing = controller.initialize().catchError((Object error) {
      if (mounted) {
        setState(() {
          _error = error is CameraException
              ? (error.description ?? "Couldn't start the camera.")
              : "Couldn't start the camera.";
        });
      }
    });
    setState(() {});
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      final file = await controller.takePicture();
      final photo = await MediaPicker.fromXFile(file);
      if (mounted) setState(() => _photo = photo);
    } catch (_) {
      if (mounted) _showError(context, "Couldn't take the photo.");
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    return Scaffold(
      appBar: AppBar(
        title: Text(photo == null ? 'Take a photo' : 'Use this photo?'),
      ),
      body: Center(child: photo == null ? _preview() : Image.memory(photo.bytes)),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: photo == null
          ? FloatingActionButton(
              tooltip: 'Take photo',
              onPressed: _error == null && !_capturing ? _capture : null,
              child: const Icon(Icons.camera_alt),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: () => setState(() => _photo = null),
                  child: const Text('Retake'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(photo),
                  child: const Text('Use photo'),
                ),
              ],
            ),
    );
  }

  Widget _preview() {
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(_error!, textAlign: TextAlign.center),
      );
    }
    final controller = _controller;
    if (controller == null) return const CircularProgressIndicator();
    return FutureBuilder<void>(
      future: _initializing,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            !controller.value.isInitialized) {
          return const CircularProgressIndicator();
        }
        return CameraPreview(controller);
      },
    );
  }
}
