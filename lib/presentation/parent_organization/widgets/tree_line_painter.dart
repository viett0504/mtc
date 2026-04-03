import 'dart:ui';

import 'package:flutter/material.dart';

class TreeLinePainter extends CustomPainter {
  final bool isLast;
  final Color color;

  TreeLinePainter({required this.isLast, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final centerX = size.width / size.width;

    if (!isLast) {
      canvas.drawLine(
        Offset(centerX, 0),
        Offset(centerX, size.height),
        paint,
      );
    } else {
      canvas.drawLine(
        Offset(centerX, 0),
        Offset(centerX, size.height / 2 + 12),
        paint,
      );
    }

    canvas.drawLine(
      Offset(centerX, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
