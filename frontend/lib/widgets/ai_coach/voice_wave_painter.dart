import 'package:flutter/material.dart';
import 'dart:math' as math;

class VoiceWavePainter extends CustomPainter {
  final double animationValue;
  final Color color;

  VoiceWavePainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    final centerY = size.height / 2;
    final width = size.width;

    for (double x = 0; x <= width; x++) {
      double y =
          centerY +
          math.sin((x / width * 2 * math.pi) + (animationValue * 2 * math.pi)) *
              15 *
              math.sin(animationValue * math.pi);
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // Draw a second wave with offset
    final path2 = Path();
    for (double x = 0; x <= width; x++) {
      double y =
          centerY +
          math.sin(
                (x / width * 2 * math.pi) -
                    (animationValue * 2 * math.pi) +
                    math.pi / 4,
              ) *
              10 *
              math.cos(animationValue * math.pi);
      if (x == 0) {
        path2.moveTo(x, y);
      } else {
        path2.lineTo(x, y);
      }
    }
    canvas.drawPath(path2, paint..color = color.withOpacity(0.3));
  }

  @override
  bool shouldRepaint(covariant VoiceWavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
