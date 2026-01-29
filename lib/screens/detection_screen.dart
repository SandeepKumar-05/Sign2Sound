import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/camera_service.dart';
import '../services/tflite_service.dart';
import '../services/tts_service.dart';
import '../services/landmark_service.dart';
import 'landmark_painter.dart';
import 'package:hand_landmarker/hand_landmarker.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final CameraService _cameraService = CameraService();
  final TfliteService _tfliteService = TfliteService();
  final TtsService _ttsService = TtsService();
  final LandmarkService _landmarkService = LandmarkService();

  String _output = "Scanning...";
  bool _isDetecting = false;
  List<Hand> _currentHands = [];

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _cameraService.initialize();
    await _tfliteService.loadModel();
    await _ttsService.initialize();
    if (mounted) {
      setState(() {});
      _startDetection();
    }
  }

  void _startDetection() async {
    if (_cameraService.controller != null && _cameraService.controller!.value.isInitialized) {
      // Use dynamic sensor orientation from camera
      int sensorOrientation = _cameraService.controller!.description.sensorOrientation;
      
      await _cameraService.startImageStream((image) async {
        if (_isDetecting) return;
        _isDetecting = true;
        
        try {
           final result = await _landmarkService.getHandsAndLandmarks(image, sensorOrientation);
           final hands = result['hands'] as List<Hand>;
           final landmarkLists = result['landmarks'] as List<List<double>>;
           
           if (mounted) {
             setState(() { _currentHands = hands; });
           }

           if (landmarkLists.isNotEmpty) {
             var prediction = await _tfliteService.runModelOnLandmarks(landmarkLists);
             if (prediction.isNotEmpty && mounted) {
                setState(() { _output = prediction; });
             }
           } else {
             if (mounted) setState(() { _output = "No Hand Detected"; });
           }
        } catch (e) {
          print("Detection error: $e");
        } finally {
          _isDetecting = false;
        }
      });
    }
  }

  @override
  void dispose() {
    _cameraService.dispose();
    _tfliteService.close();
    _ttsService.stop();
    _landmarkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraService.controller == null || !_cameraService.controller!.value.isInitialized) {
        return const Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: CircularProgressIndicator(color: Colors.deepPurpleAccent),
          ),
        );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full-screen Camera Preview
          Positioned.fill(
            child: Transform.scale(
              scale: _cameraService.controller!.value.aspectRatio < 1 
                  ? 1 / (_cameraService.controller!.value.aspectRatio * MediaQuery.of(context).size.aspectRatio)
                  : MediaQuery.of(context).size.aspectRatio / _cameraService.controller!.value.aspectRatio,
              child: Center(
                child: AspectRatio(
                  aspectRatio: _cameraService.controller!.value.aspectRatio,
                  child: CameraPreview(_cameraService.controller!),
                ),
              ),
            ),
          ),

          // Landmarks Overlay with Glow
          Positioned.fill(
            child: CustomPaint(
              painter: LandmarkPainter(_currentHands),
            ),
          ),
          
          // Futuristic Overlay Elements
          _buildTopBar(),
          _buildDetectionResult(),
          
          // Side Controls
          Positioned(
            right: 20,
            top: MediaQuery.of(context).size.height * 0.3,
            child: Column(
              children: [
                _buildSideButton(Icons.volume_up_rounded, () => _ttsService.speak(_output)),
                const SizedBox(height: 20),
                _buildSideButton(Icons.flash_on_rounded, () {
                  // Toggle Flash logic if available
                }),
                const SizedBox(height: 20),
                _buildSideButton(Icons.flip_camera_ios_rounded, () {
                  // Flip camera logic
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Text(
                  "AI ACTIVE",
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionResult() {
    return Positioned(
      bottom: 40,
      left: 20,
      right: 20,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.2),
              blurRadius: 40,
              spreadRadius: 5,
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
             filter: ColorFilter.mode(Colors.black.withOpacity(0.2), BlendMode.darken),
             child: Padding(
              padding: const EdgeInsets.all(25),
              child: Row(
                children: [
                   Container(
                     padding: const EdgeInsets.all(12),
                     decoration: BoxDecoration(
                       color: Colors.white.withOpacity(0.1),
                       shape: BoxShape.circle,
                     ),
                     child: const Icon(Icons.translate_rounded, color: Colors.white, size: 30),
                   ),
                   const SizedBox(width: 20),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         Text(
                           "DETECTED SIGN",
                           style: GoogleFonts.outfit(
                             fontSize: 12,
                             fontWeight: FontWeight.bold,
                             color: Colors.white.withOpacity(0.6),
                             letterSpacing: 2,
                           ),
                         ),
                         const SizedBox(height: 5),
                         FittedBox(
                           fit: BoxFit.scaleDown,
                           alignment: Alignment.centerLeft,
                           child: Text(
                             _output.isEmpty ? "Waiting..." : _output,
                             style: GoogleFonts.outfit(
                               fontSize: 48,
                               fontWeight: FontWeight.bold,
                               color: Colors.white,
                               shadows: [
                                 Shadow(
                                   color: Colors.blueAccent.withOpacity(0.5),
                                   blurRadius: 20,
                                 )
                               ],
                             ),
                           ),
                         ),
                       ],
                     ),
                   ),
                   // Optional: Add a small confidence indicator or similar
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSideButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
