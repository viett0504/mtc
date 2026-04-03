// border_painter.dart
import 'package:flutter/material.dart';

class BorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const cornerLength = 40.0;
    const radius = 12.0;

    // Top-left
    canvas.drawLine(const Offset(radius, 0), const Offset(cornerLength, 0), paint);
    canvas.drawLine(const Offset(0, radius), const Offset(0, cornerLength), paint);
    canvas.drawArc(const Rect.fromLTWH(0, 0, radius * 2, radius * 2), 3.14, 1.57, false, paint);

    // Top-right
    canvas.drawLine(Offset(size.width - cornerLength, 0), Offset(size.width - radius, 0), paint);
    canvas.drawLine(Offset(size.width, radius), Offset(size.width, cornerLength), paint);
    canvas.drawArc(Rect.fromLTWH(size.width - radius * 2, 0, radius * 2, radius * 2), 4.71, 1.57, false, paint);

    // Bottom-left
    canvas.drawLine(Offset(0, size.height - cornerLength), Offset(0, size.height - radius), paint);
    canvas.drawLine(Offset(radius, size.height), Offset(cornerLength, size.height), paint);
    canvas.drawArc(Rect.fromLTWH(0, size.height - radius * 2, radius * 2, radius * 2), 1.57, 1.57, false, paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width, size.height - cornerLength), Offset(size.width, size.height - radius), paint);
    canvas.drawLine(Offset(size.width - cornerLength, size.height), Offset(size.width - radius, size.height), paint);
    canvas.drawArc(
      Rect.fromLTWH(size.width - radius * 2, size.height - radius * 2, radius * 2, radius * 2),
      0,
      1.57,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
