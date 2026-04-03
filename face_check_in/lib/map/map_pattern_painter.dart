// Custom painter để vẽ pattern cho map placeholder
import 'package:flutter/material.dart';

class MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.grey.shade300
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;

    // Vẽ grid pattern
    const gridSize = 40.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Vẽ một vài "đường" giả lập
    final pathPaint =
        Paint()
          ..color = Colors.grey.shade400
          ..strokeWidth = 3.0
          ..style = PaintingStyle.stroke;

    final path1 =
        Path()
          ..moveTo(size.width * 0.2, size.height * 0.3)
          ..lineTo(size.width * 0.5, size.height * 0.4)
          ..lineTo(size.width * 0.8, size.height * 0.6);

    final path2 =
        Path()
          ..moveTo(size.width * 0.1, size.height * 0.5)
          ..lineTo(size.width * 0.4, size.height * 0.5)
          ..lineTo(size.width * 0.6, size.height * 0.7);

    canvas.drawPath(path1, pathPaint);
    canvas.drawPath(path2, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
