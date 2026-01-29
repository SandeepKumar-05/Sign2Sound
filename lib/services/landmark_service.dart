
import 'package:hand_landmarker/hand_landmarker.dart';
import 'package:camera/camera.dart';

class LandmarkService {
  HandLandmarkerPlugin? _plugin;

  LandmarkService() {
    print("LandmarkService: Initializing HandLandmarkerPlugin...");
    try {
      _plugin = HandLandmarkerPlugin.create(
        numHands: 2,
        minHandDetectionConfidence: 0.5, // Lowered slightly to be more sensitive
        delegate: HandLandmarkerDelegate.gpu,
      );
      print("LandmarkService: Plugin created successfully.");
    } catch (e) {
      print("LandmarkService: Error creating plugin: $e");
    }
  }

  Future<Map<String, dynamic>> getHandsAndLandmarks(CameraImage image, int sensorOrientation) async {
    if (_plugin == null) return {'hands': <Hand>[], 'landmarks': <List<double>>[]};

    try {
      final hands = _plugin!.detect(image, sensorOrientation);
      List<List<double>> processedLandmarks = [];
      
      // Determine if mirroring is needed (front camera is usually 270)
      bool isFrontCamera = sensorOrientation == 270;

      for (var hand in hands) {
        List<double> coordinates = [];
        
        // Wrist is usually index 0
        final wrist = hand.landmarks[0];
        
        for (var landmark in hand.landmarks) {
          // 1. Mirroring if front camera
          double x = isFrontCamera ? (1.0 - landmark.x) : landmark.x;
          double y = landmark.y;
          double z = landmark.z;

          // 2. Standardize/Minimize: Subtract wrist position to make it relative
          // Note: Some models prefer this, others prefer raw. 
          // We will try raw first, but we keep this logic ready.
          // x -= wrist.x; y -= wrist.y; z -= wrist.z;

          coordinates.add(x);
          coordinates.add(y);
          coordinates.add(z);
        }
        
        if (coordinates.length == 63) {
          processedLandmarks.add(coordinates);
        }
      }
      
      return {
        'hands': hands,
        'landmarks': processedLandmarks,
      };
    } catch (e) {
      print("LandmarkService Error: $e");
      return {'hands': <Hand>[], 'landmarks': <List<double>>[]};
    }
  }

  void dispose() {
    _plugin?.dispose();
  }
}
