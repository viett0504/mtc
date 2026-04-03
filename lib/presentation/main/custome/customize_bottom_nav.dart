import 'package:flutter/material.dart';

class BNBCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();

    const double cornerRadius = 22; // bo 2 góc trên
    final double center = size.width / 2;
    const double bumpWidth = 140.0;
    const double topHeight = -30.0;

    // BẮT ĐẦU TỪ GÓC TRÁI DƯỚI LÊN
    path.moveTo(0, cornerRadius);
    // Góc trái trên bo
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    // Chạy tới trước notch
    path.lineTo(center - bumpWidth / 2, 0);

    // Notch ở giữa
    path.cubicTo(
      center - bumpWidth / 4,
      0,
      center - bumpWidth / 4,
      topHeight,
      center,
      topHeight,
    );
    path.cubicTo(
      center + bumpWidth / 4,
      topHeight,
      center + bumpWidth / 4,
      0,
      center + bumpWidth / 2,
      0,
    );

    // 🟢 QUAN TRỌNG: thêm đoạn thẳng tới sát góc phải
    path.lineTo(size.width - cornerRadius, 0);

    // Góc phải trên bo
    path.quadraticBezierTo(size.width, 0, size.width, cornerRadius);

    // Xuống dưới & đóng path
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    // Bóng đổ
    canvas.drawShadow(path, Colors.black.withOpacity(0.15), 8, true);
    // Nền
    canvas.drawPath(path, paint);
    // Viền
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
