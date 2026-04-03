// hole_clipper.dart
import 'dart:ui';

import 'package:flutter/material.dart';

class HoleClipper extends CustomClipper<Path> {
  final double size;
  HoleClipper(this.size);

  @override
  Path getClip(Size screenSize) {
    final path = Path()..addRect(Rect.fromLTWH(0, 0, screenSize.width, screenSize.height));
    final hole = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: screenSize.center(Offset.zero), width: size, height: size),
          const Radius.circular(16),
        ),
      );
    return Path.combine(PathOperation.difference, path, hole);
  }

  @override
  bool shouldReclip(_) => false;
}
