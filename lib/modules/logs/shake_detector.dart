import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:base_getx/modules/logs/api_log_screen.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:get/get.dart';

class ShakeDetector {
  static final List<DateTime> _shakeTimestamps = [];
  static DateTime? _lastTriggerTime;
  static bool _isShowingLogScreen = false;

  static const int requiredShakes = 3;
  static const Duration window = Duration(seconds: 2);
  static const double threshold = 22.0;
  static const Duration cooldown = Duration(seconds: 5);

  static void start(BuildContext context) {
    if (!_shouldEnableShake()) return;

    accelerometerEvents.listen((AccelerometerEvent event) {
      final gForce = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      final now = DateTime.now();

      if (gForce > threshold) {
        if (_lastTriggerTime != null && now.difference(_lastTriggerTime!) < cooldown) return;

        _shakeTimestamps.add(now);
        _shakeTimestamps.removeWhere((t) => now.difference(t) > window);

        if (_shakeTimestamps.length >= requiredShakes) {
          _shakeTimestamps.clear();

          if (_isShowingLogScreen) return;

          _lastTriggerTime = now;
          _isShowingLogScreen = true;

          try {
            Future? openScreen;

            if (Get.isRegistered<NavigatorObserver>()) {
              openScreen = Get.to(() => const ApiLogScreen());
            } else {
              openScreen = Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ApiLogScreen()),
              );
            }

            openScreen?.then((_) {
              _isShowingLogScreen = false;
            });
          } catch (e) {
            _isShowingLogScreen = false;
          }
        }
      }
    });
  }

  static bool _shouldEnableShake() {
    return kDebugMode || AppConstants.subDomain == 'hrmtest';
  }
}
