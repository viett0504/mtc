import 'package:flutter/services.dart';

class BrightnessChannel {
  static const _channel = MethodChannel('brightness_control');

  /// Tăng độ sáng lên tối đa
  static Future<void> setMaxBrightness() async {
    try {
      await _channel.invokeMethod('setMaxBrightness');
    } catch (e) {}
  }

  /// Khôi phục độ sáng ban đầu
  static Future<void> restoreBrightness() async {
    try {
      await _channel.invokeMethod('restoreBrightness');
    } catch (e) {}
  }
}
