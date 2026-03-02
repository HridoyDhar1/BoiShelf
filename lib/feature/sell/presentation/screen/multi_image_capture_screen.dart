import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

class MultiImageCaptureScreen extends StatefulWidget {
  final List<File> initialImages;

  const MultiImageCaptureScreen({Key? key, this.initialImages = const []})
    : super(key: key);

  @override
  State<MultiImageCaptureScreen> createState() =>
      _MultiImageCaptureScreenState();
}

class _MultiImageCaptureScreenState extends State<MultiImageCaptureScreen> {
  final _logger = Logger();
  late CameraController _cameraController;
  late Future<void> _initializeControllerFuture;

  List<File> _capturedImages = [];
  int _currentStep = 0;

  final List<CaptureStep> _steps = [
    CaptureStep(
      title: 'Book Front Cover',
      description: 'Capture a clear photo of the front cover',
      icon: Icons.book,
      angleHint: 'Position the book flat, straight-on view',
    ),
    CaptureStep(
      title: 'Book Back Cover',
      description: 'Capture a clear photo of the back cover',
      icon: Icons.receipt,
      angleHint: 'Flip and photograph the back cover',
    ),
    CaptureStep(
      title: 'Book Spine',
      description: 'Capture the spine of the book',
      icon: Icons.bookmark,
      angleHint: 'Angle the book to show the spine clearly',
    ),
    CaptureStep(
      title: 'Book Condition Details',
      description: 'Close-up of any damage or wear (optional)',
      icon: Icons.zoom_in,
      angleHint: 'Show any tears, marks, or damage details',
      optional: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _capturedImages = List.from(widget.initialImages);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final firstCamera = cameras.first;

      _cameraController = CameraController(firstCamera, ResolutionPreset.high);

      _initializeControllerFuture = _cameraController.initialize();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      _logger.e('Error initializing camera: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  Future<void> _takePicture() async {
    try {
      await _initializeControllerFuture;
      final image = await _cameraController.takePicture();
      final imageFile = File(image.path);

      setState(() {
        _capturedImages.add(imageFile);
      });

      // Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_steps[_currentStep].title} captured!'),
          duration: const Duration(milliseconds: 1500),
        ),
      );

      // Move to next step if not optional
      if (_currentStep < _steps.length - 1) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            setState(() {
              _currentStep++;
            });
          }
        });
      }
    } catch (e) {
      _logger.e('Error taking picture: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  void _skipOptional() {
    Navigator.pop(context, _capturedImages);
  }

  void _useExistingPhotos() async {
    // Return with current images
    Navigator.pop(context, _capturedImages);
  }

  void _retakeCurrentPhoto() {
    if (_capturedImages.isNotEmpty) {
      setState(() {
        _capturedImages.removeLast();
      });
    }
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capture Book Images'), elevation: 0),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              children: [
                // Progress indicator
                LinearProgressIndicator(
                  value: (_currentStep + 1) / _steps.length,
                  minHeight: 4,
                ),
                Expanded(
                  child: Stack(
                    children: [
                      // Camera preview
                      CameraPreview(_cameraController),
                      // Overlay with guidance
                      _buildCaptureOverlay(),
                    ],
                  ),
                ),
                // Bottom controls
                _buildBottomControls(),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  Widget _buildCaptureOverlay() {
    final currentStep = _steps[_currentStep];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.3),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.5),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top info
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Step ${_currentStep + 1} of ${_steps.length}${currentStep.optional ? ' (Optional)' : ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  currentStep.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentStep.description,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          // Center hint frame
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 280,
                  height: 350,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        currentStep.angleHint,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Empty space
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    final currentStep = _steps[_currentStep];
    final isCaptured = _capturedImages.length > _currentStep;

    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image preview row
          if (_capturedImages.isNotEmpty)
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _capturedImages.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onLongPress: () {
                      setState(() {
                        _capturedImages.removeAt(index);
                      });
                    },
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _capturedImages[index],
                            width: 70,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          // Action buttons
          Row(
            children: [
              if (isCaptured)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _retakeCurrentPhoto,
                    child: const Text('Retake'),
                  ),
                ),
              if (isCaptured) const SizedBox(width: 12),
              Expanded(
                flex: isCaptured ? 1 : 2,
                child: ElevatedButton.icon(
                  onPressed: _takePicture,
                  icon: const Icon(Icons.camera_alt),
                  label: Text(isCaptured ? 'Next' : 'Capture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Secondary actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: currentStep.optional
                      ? _skipOptional
                      : (_capturedImages.length >= _currentStep + 1
                            ? _useExistingPhotos
                            : null),
                  child: Text(
                    currentStep.optional ? 'Skip This' : 'Use Photos',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CaptureStep {
  final String title;
  final String description;
  final IconData icon;
  final String angleHint;
  final bool optional;

  CaptureStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.angleHint,
    this.optional = false,
  });
}
