import 'dart:math';
import 'package:flutter/material.dart';

class DeviceUtils {
  /// Kiểm tra thiết bị có phải tablet không dựa vào chiều ngắn của màn hình.
  static bool isTablet(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    return shortestSide >= 600;
  }

  /// Kiểm tra thiết bị có phải là landscape tablet
  static bool isTabletLandscape(BuildContext context) {
    final isTablet = DeviceUtils.isTablet(context);
    final orientation = MediaQuery.of(context).orientation;
    return isTablet && orientation == Orientation.landscape;
  }

  /// Kiểm tra thiết bị có phải là portrait tablet
  static bool isTabletPortrait(BuildContext context) {
    final isTablet = DeviceUtils.isTablet(context);
    final orientation = MediaQuery.of(context).orientation;
    return isTablet && orientation == Orientation.portrait;
  }

  /// Tính đường chéo của màn hình (không bắt buộc nhưng có thể dùng cho logic nâng cao)
  static double screenDiagonal(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return sqrt((size.width * size.width) + (size.height * size.height));
  }
}
