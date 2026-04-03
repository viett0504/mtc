// Hàm sinh màu ngẫu nhiên không trùng với màu trong array
import 'dart:math';
import 'dart:ui';

import 'package:base_getx/config/style/app_colors.dart';

Color generateUniqueColor(Random random) {
  Color newColor;
  int attempts = 0;
  const maxAttempts = 100;

  do {
    newColor = Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
    attempts++;

    // Kiểm tra xem màu mới có quá giống màu nào trong array không
    bool isSimilar = AppColors.defaultColors.any((existingColor) {
      return _colorDistance(newColor, existingColor) < 50; // Ngưỡng độ khác biệt
    });

    if (!isSimilar || attempts >= maxAttempts) {
      break;
    }
  } while (true);

  return newColor;
}

// Tính khoảng cách giữa 2 màu (Euclidean distance)
double _colorDistance(Color c1, Color c2) {
  final r = c1.red - c2.red;
  final g = c1.green - c2.green;
  final b = c1.blue - c2.blue;
  return sqrt(r * r + g * g + b * b);
}
