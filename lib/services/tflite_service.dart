
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class TfliteService {
  Interpreter? _interpreter;
  bool _isModelLoaded = false;
  List<String> _labels = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'
  ]; 

  bool get isModelLoaded => _isModelLoaded;

  Future<void> loadModel() async {
    try {
      final options = InterpreterOptions();
      // Only add delegate if on Android and necessary, often better to leave auto
      // if (Platform.isAndroid) options.addDelegate(XNNPackDelegate()); 
      
      try {
         // Try loading the new model first
         _interpreter = await Interpreter.fromAsset('assets/best_64.tflite', options: options);
         print('Loaded best_64.tflite');
      } catch (e) {
         print('best_64.tflite not found or failed, falling back to iso_model.tflite');
         _interpreter = await Interpreter.fromAsset('assets/sign_language_model.tflite', options: options);
         print('Loaded sign_language_model.tflite');
      }

      _isModelLoaded = true;
      
      // Update labels based on output shape if possible, but for now assuming A-Z if using best_64
      // You might need dynamic label loading if models differ significantly in classes.
      
    } catch (e) {
      print('Failed to load any model: $e');
      _isModelLoaded = false;
    }
  }

  Future<String> runModelOnLandmarks(List<List<double>> handLandmarks) async {
    if (!_isModelLoaded || _interpreter == null) return "...";

    try {
      // Model expects [1, 2, 63]
      // Pad to 2 hands if only 1 is detected
      var input = List.generate(1, (i) => List.generate(2, (j) => List.filled(63, 0.0)));
      
      for (int i = 0; i < handLandmarks.length && i < 2; i++) {
        input[0][i] = handLandmarks[i];
      }

      final outputShape = _interpreter!.getOutputTensors().first.shape;
      var output = List.filled(outputShape.reduce((a, b) => a * b), 0.0).reshape(outputShape);
      
      _interpreter!.run(input, output);

      List<dynamic> probabilities;
      if (outputShape.length == 2) {
        probabilities = output[0] as List<dynamic>;
      } else {
        probabilities = output as List<dynamic>;
      }
      // print("TfliteService: Model raw output probabilities: $probabilities");

      int maxIndex = -1;
      double maxProb = 0.0;

      for (int i = 0; i < probabilities.length; i++) {
        if (probabilities[i] > maxProb) {
          maxProb = probabilities[i];
          maxIndex = i;
        }
      }

      print("TfliteService: Max index: $maxIndex, Max prob: $maxProb");

      if (maxProb > 0.4 && maxIndex != -1 && maxIndex < _labels.length) {
        print("TfliteService: Predicted Sign: ${_labels[maxIndex]}");
        return _labels[maxIndex];
      } else {
        print("TfliteService: Low confidence or no prediction.");
      }
    } catch (e) {
      print("TfliteService: Inference error: $e");
    }
    
    return "";
  }

  void close() {
    _interpreter?.close();
  }
}
