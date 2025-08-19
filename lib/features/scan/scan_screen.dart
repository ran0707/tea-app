import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import '../recommendation /recommendation_chat_screen.dart';
import '../scan/scan_service.dart';


class ScanScreen extends StatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _initializingCamera = false;
  bool _loading = false;

  File? _image;
  PestScanService? _scanService;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initServices();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCamera();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed && _image == null && !_cameraReady) {
      _initCamera();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _disposeCamera();
    }
  }

  Future<void> _initServices() async {
    debugPrint('Loading scan service...');
    _scanService = await PestScanService.create();
    debugPrint('Scan service ready.');
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (_cameraReady || _initializingCamera) return;
    setState(() {
      _initializingCamera = true;
      _error = null;
    });
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _cameraReady = false;
          _initializingCamera = false;
          _error = 'No camera found';
        });
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
        _initializingCamera = false;
      });
      debugPrint('Camera ready.');
    } catch (e) {
      debugPrint('Camera error: $e');
      if (!mounted) return;
      setState(() {
        _cameraReady = false;
        _initializingCamera = false;
        _error = 'Camera failed: $e';
      });
    }
  }

  Future<void> _disposeCamera() async {
    try {
      await _cameraController?.dispose();
    } catch (e) {
      debugPrint('Camera dispose error: $e');
    }
    if (!mounted) return;
    setState(() {
      _cameraController = null;
      _cameraReady = false;
    });
  }

  Future<void> _captureImage() async {
    if (!_cameraReady || _loading) return;
    setState(() => _loading = true);
    try {
      debugPrint('Capturing image...');
      final file = await _cameraController!.takePicture();
      // release camera to avoid buffer spam during processing
      await _disposeCamera();
      if (!mounted) return;
      setState(() {
        _image = File(file.path);
        _loading = false;
      });
      await _runDetectionAndGo();
    } catch (e) {
      debugPrint('Capture failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Failed to capture: $e';
      });
    }
  }

  Future<void> _pickFromGallery() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _image = null;
    });
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
      );
      if (picked == null) {
        setState(() => _loading = false);
        return;
      }
      await _disposeCamera(); // not previewing while processing
      if (!mounted) return;
      setState(() {
        _image = File(picked.path);
        _loading = false;
      });
      await _runDetectionAndGo();
    } catch (e) {
      debugPrint('Gallery pick failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gallery error: $e';
      });
    }
  }

  Future<void> _runDetectionAndGo() async {
    if (_image == null || _scanService == null) {
      debugPrint('Model or image not ready');
      return;
    }
    setState(() => _loading = true);
    try {
      debugPrint('Running detection on: ${_image!.path}');
      final dets = await _scanService!.detect(_image!);

      // choose the top detection (or fallback)
      String title = 'No pest detected';
      double conf = 0.0;
      if (dets.isNotEmpty) {
        title = dets.first.className;
        conf = dets.first.confidence;
      }
      setState(() => _loading = false);

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RecommendationChatScreen(
            imageFile: _image!,
            detectedClass: title,
            //confidence: conf,
          ),
        ),
      );

      // user came back → reset image and re-open camera
      if (!mounted) return;
      setState(() {
        _image = null;
      });
      _initCamera();
    } catch (e) {
      debugPrint('Inference failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Prediction failed: $e';
      });
      // After error, reopen camera for retry
      _initCamera();
    }
  }

  Widget _topBar() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.photo_library, color: Colors.white),
          onPressed: _loading ? null : _pickFromGallery,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: true,
        bottom: true,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_image == null)
              (_cameraReady && _cameraController != null)
                  ? CameraPreview(_cameraController!)
                  : const Center(child: CircularProgressIndicator())
            else
              Positioned.fill(child: Image.file(_image!, fit: BoxFit.cover)),
            Positioned(left: 0, right: 0, top: 0, child: _topBar()),
            if (_image == null && _cameraReady && !_loading)
              Positioned(
                left: 0,
                right: 0,
                bottom: 32,
                child: Center(
                  child: GestureDetector(
                    onTap: _captureImage,
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(width: 7, color: Colors.white54),
                      ),
                    ),
                  ),
                ),
              ),
            if (_loading)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            if (_error != null)
              Center(
                child: Container(
                  color: Colors.black.withOpacity(0.7),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
