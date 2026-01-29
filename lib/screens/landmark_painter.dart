
import 'package:flutter/material.dart';
import 'package:hand_landmarker/hand_landmarker.dart';

class LandmarkPainter extends CustomPainter {
  final List<Hand> hands;
  LandmarkPainter(this.hands);

  @override
  void paint(Canvas canvas, Size size) {
    // Premium glow paint for joints
    final jointPaint = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    // Sleek paint for connections
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (var hand in hands) {
      // Draw connections first
      final landmarks = hand.landmarks;
      
      void drawConnection(int start, int end) {
        final p1 = Offset(landmarks[start].x * size.width, landmarks[start].y * size.height);
        final p2 = Offset(landmarks[end].x * size.width, landmarks[end].y * size.height);
        canvas.drawLine(p1, p2, linePaint);
      }

      // Wrist to fingers
      drawConnection(0, 1); drawConnection(1, 2); drawConnection(2, 3); drawConnection(3, 4); // Thumb
      drawConnection(0, 5); drawConnection(5, 6); drawConnection(6, 7); drawConnection(7, 8); // Index
      drawConnection(5, 9); drawConnection(9, 10); drawConnection(10, 11); drawConnection(11, 12); // Middle
      drawConnection(9, 13); drawConnection(13, 14); drawConnection(14, 15); drawConnection(15, 16); // Ring
      drawConnection(13, 17); drawConnection(17, 18); drawConnection(18, 19); drawConnection(19, 20); // Pinky
      drawConnection(0, 17);

      // Draw joints
      for (var landmark in landmarks) {
        final center = Offset(landmark.x * size.width, landmark.y * size.height);
        canvas.drawCircle(center, 4, jointPaint);
        canvas.drawCircle(center, 2, Paint()..color = Colors.white);
      }
    }
  }

  @override
  bool shouldRepaint(covariant LandmarkPainter oldDelegate) => true;
}
