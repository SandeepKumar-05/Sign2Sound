import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../services/camera_service.dart';
import '../services/tflite_service.dart';
import '../services/landmark_service.dart';
import 'landmark_painter.dart';
import 'package:hand_landmarker/hand_landmarker.dart';

class PracticeScreen extends StatefulWidget {
  final String targetSign;
  const PracticeScreen({super.key, required this.targetSign});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final CameraService _cameraService = CameraService();
  final TfliteService _tfliteService = TfliteService();
  final LandmarkService _landmarkService = LandmarkService();
  
  String _currentPrediction = "Scanning...";
  bool _isMatched = false;
  bool _isDetecting = false;
  List<Hand> _currentHands = [];

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _cameraService.initialize();
    await _tfliteService.loadModel();
    if (mounted) {
      setState(() {});
      _startDetection();
    }
  }

  void _startDetection() async {
    if (_cameraService.controller != null && _cameraService.controller!.value.isInitialized) {
      int sensorOrientation = _cameraService.controller!.description.sensorOrientation;
      await _cameraService.startImageStream((image) async {
        if (_isDetecting || _isMatched) return;
        _isDetecting = true;
        
        try {
          final result = await _landmarkService.getHandsAndLandmarks(image, sensorOrientation);
          final hands = result['hands'] as List<Hand>;
          final landmarkLists = result['landmarks'] as List<List<double>>;
          
          if (mounted) {
            setState(() { _currentHands = hands; });
          }

          if (landmarkLists.isNotEmpty) {
            final prediction = await _tfliteService.runModelOnLandmarks(landmarkLists);
            if (mounted) {
              setState(() {
                _currentPrediction = prediction;
                if (prediction.toUpperCase() == widget.targetSign.toUpperCase()) {
                  _isMatched = true;
                }
              });
            }
          }
        } catch (e) {
          print("Practice inference error: $e");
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
    _landmarkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraService.controller == null || !_cameraService.controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text("Alphabet '${widget.targetSign}'", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // AI Prompt Section
          _buildAIPrompt(),
          
          Expanded(
            flex: 4,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 30, offset: const Offset(0, 15))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Camera Feed
                    _cameraService.controller != null 
                      ? CameraPreview(_cameraService.controller!)
                      : const Center(child: CircularProgressIndicator()),
                    
                    // Landmarks
                    Positioned.fill(
                      child: CustomPaint(
                        painter: LandmarkPainter(_currentHands),
                      ),
                    ),
                    
                    // Match Overlay
                    if (_isMatched)
                      Container(
                        color: Colors.green.withOpacity(0.7),
                        child: BackdropFilter(
                          filter: ColorFilter.mode(Colors.black.withOpacity(0.1), BlendMode.darken),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.stars_rounded, size: 100, color: Colors.white),
                                const SizedBox(height: 20),
                                Text(
                                  "BRILLIANT!",
                                  style: GoogleFonts.outfit(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          
          // Bottom Feedback
          Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isMatched ? "SUCCESS" : "CURRENT PREDICTION",
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _isMatched ? Colors.green : Colors.grey,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Text(
                        _isMatched ? widget.targetSign : _currentPrediction,
                        style: GoogleFonts.outfit(
                          fontSize: 28, 
                          fontWeight: FontWeight.bold, 
                          color: _isMatched ? Colors.green : Colors.deepPurple
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (_isMatched)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 0,
                      ),
                      child: Text(
                        "Next Alphabet",
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIPrompt() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
           SizedBox(
            height: 60,
            width: 60,
            child: Lottie.network(
              'https://assets5.lottiefiles.com/packages/lf20_at6mdfsw.json',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.deepPurple.withOpacity(0.1)),
              ),
              child: Text(
                _isMatched 
                    ? "Wow! You nailed it! Moving on? " 
                    : "Show me the sign for '${widget.targetSign}' clearly in front of the camera.",
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: Colors.black87,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
