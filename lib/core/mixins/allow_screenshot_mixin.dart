import 'package:flutter/material.dart';
import 'package:base_getx/core/sources/services/screenshot_protector.dart';

mixin AllowScreenshotMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    _disableProtection();
  }

  @override
  void dispose() {
    _enableProtection();
    super.dispose();
  }

  Future<void> _disableProtection() async {
    try {
      await ScreenshotProtector.disableProtection();
    } catch (e) {
      debugPrint('Error disabling protection: $e');
    }
  }

  Future<void> _enableProtection() async {
    try {
      await ScreenshotProtector.enableProtection();
    } catch (e) {
      debugPrint('Error enabling protection: $e');
    }
  }
}
