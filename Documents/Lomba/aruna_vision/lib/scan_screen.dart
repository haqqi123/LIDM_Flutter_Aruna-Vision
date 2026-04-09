import 'dart:async';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'routes.dart';

class ScanScreen extends StatefulWidget {
  final String studentName;

  const ScanScreen({super.key, required this.studentName});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  static const _mockTopics = ['Alphabet', 'Numbers', 'Colors', 'Shapes'];
  late String _statusText;
  String? _detectedTopic;
  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _cameraFailed = false;

  @override
  void initState() {
    super.initState();
    _statusText = 'Preparing camera...';
    _initializeCamera();
    _startMockScan();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (!mounted) return;
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _cameraController!.initialize();
      if (!mounted) return;
      setState(() {
        _cameraReady = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cameraFailed = true;
        _statusText = 'Camera not available. Showing mock scan instead.';
      });
    }
  }

  void _startMockScan() {
    Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _statusText = 'Scanning flashcard...';
      });
    });

    Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      final random = Random();
      final topic = _mockTopics[random.nextInt(_mockTopics.length)];
      setState(() {
        _detectedTopic = topic;
        _statusText = 'Detected topic: $topic';
      });
    });

    Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      final topic = _detectedTopic ?? _mockTopics.first;
      Navigator.pushReplacementNamed(
        context,
        ArunaVisionRoutes.learning,
        arguments: {
          'studentName': widget.studentName,
          'topic': topic,
        },
      );
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Widget _buildCameraPreview() {
    if (_cameraFailed) {
      return const Center(
        child: Text(
          'Camera not available. Showing a mock preview instead.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      );
    }
    if (_cameraReady && _cameraController != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CameraPreview(_cameraController!),
      );
    }
    return const Center(
      child: CircularProgressIndicator(color: Colors.teal),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Flashcard'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Hello ${widget.studentName}!',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              const Text(
                'Hold the camera over the flashcard. The app uses the device camera and mock detection for this demo.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha((0.08 * 255).round()),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Expanded(child: _buildCameraPreview()),
                      const SizedBox(height: 16),
                      Text(
                        _statusText,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      if (_detectedTopic == null)
                        const CircularProgressIndicator(color: Colors.teal)
                      else
                        Column(
                          children: [
                            const SizedBox(height: 12),
                            const Icon(
                              Icons.check_circle,
                              size: 72,
                              color: Colors.green,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Great! Topic found.',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.green[800],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'The learning screen will open automatically after the scan is complete.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
