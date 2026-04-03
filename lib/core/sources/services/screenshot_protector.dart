import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart'; // Yêu cầu package GetX cho Get.snackbar
import 'package:no_screenshot/no_screenshot.dart'; // Yêu cầu package no_screenshot cho iOS

/// Lớp bảo vệ chụp màn hình lai (Hybrid Screenshot Protector)
/// - iOS: Sử dụng package 'no_screenshot'
/// - Android: Sử dụng MethodChannel và EventChannel tự xây dựng (từ Kotlin)
class ScreenshotProtector {
  // === Cấu hình iOS (sử dụng package no_screenshot) ===
  static final _noScreenshot = NoScreenshot.instance;

  // === Cấu hình Android (sử dụng MethodChannel tự tạo) ===
  // Tên MethodChannel phải khớp với tên trong Kotlin/Swift
  static const _androidMethodChannel = MethodChannel('screenshot_protector');
  // Tên EventChannel phải khớp với tên trong Kotlin/Swift
  static const _androidEventChannel = EventChannel('screenshot_protector/events');

  // Trạng thái cục bộ
  static bool _isEnabled = false;
  static bool _isListening = false;

  // ============================================================================
  // Các Phương Thức Công Khai
  // ============================================================================

  /// Kích hoạt bảo vệ chụp màn hình cho nền tảng hiện tại
  static Future<void> enableProtection() async {
    if (_isEnabled) {
      //   debugPrint('Protection already enabled');
      return;
    }

    try {
      if (Platform.isIOS) {
        await _enableIosProtection();
      } else if (Platform.isAndroid) {
        await _enableAndroidProtection();
      }

      _isEnabled = true;
      //   debugPrint('Screenshot protection enabled (${Platform.operatingSystem})');
    } catch (e) {
      //   debugPrint('Error enabling protection: $e');
      // Có thể ném lỗi hoặc xử lý một cách nhẹ nhàng hơn
    }
  }

  /// Vô hiệu hóa bảo vệ chụp màn hình
  static Future<void> disableProtection() async {
    if (!_isEnabled) {
      //   debugPrint('Protection not enabled');
      return;
    }

    try {
      if (Platform.isIOS) {
        await _disableIosProtection();
      } else if (Platform.isAndroid) {
        await _disableAndroidProtection();
      }

      _isEnabled = false;
      //   debugPrint('Screenshot protection disabled');
    } catch (e) {
      //   debugPrint('Error disabling protection: $e');
    }
  }

  /// Kiểm tra xem bảo vệ có đang được kích hoạt hay không
  static Future<bool> isProtectionEnabled() async {
    try {
      if (Platform.isIOS) {
        // no_screenshot không có trạng thái, trả về trạng thái cục bộ
        return _isEnabled;
      } else if (Platform.isAndroid) {
        // Gọi native method để lấy trạng thái chính xác từ Kotlin
        return await _androidMethodChannel.invokeMethod('isProtectionEnabled') ?? false;
      }
    } catch (e) {
      //   debugPrint('Error checking protection status: $e');
    }
    return _isEnabled;
  }

  /// Bật/Tắt bảo vệ
  static Future<void> toggleProtection() async {
    if (_isEnabled) {
      await disableProtection();
    } else {
      await enableProtection();
    }
  }

  /// Trả về trạng thái bảo vệ dưới dạng chuỗi
  static String getStatusText() {
    return _isEnabled ? 'Đã Bảo Vệ' : 'Chưa Bảo Vệ';
  }

  /// Lấy thông tin nền tảng đang sử dụng
  static String getPlatformInfo() {
    if (Platform.isIOS) {
      return 'iOS (no_screenshot)';
    } else if (Platform.isAndroid) {
      return 'Android (MethodChannel)';
    }
    return 'Nền tảng không xác định';
  }

  // ============================================================================
  // iOS Implementation (no_screenshot package)
  // ============================================================================

  static Future<void> _enableIosProtection() async {
    // Bật chặn chụp màn hình
    await _noScreenshot.screenshotOff();
    // debugPrint('iOS no_screenshot enabled: $result');

    // Bắt đầu lắng nghe sự kiện chụp màn hình (chỉ cảnh báo)
    if (!_isListening) {
      _noScreenshot.screenshotStream.listen((value) {
        // if (value.isScreenshotProtectionOn) {
        _handleIosScreenshotDetected();
        // }
      });
      _isListening = true;
    }
  }

  static Future<void> _disableIosProtection() async {
    // Tắt chặn chụp màn hình
    await _noScreenshot.screenshotOn();
    // debugPrint('iOS no_screenshot disabled: $result');
  }

  static void _handleIosScreenshotDetected() {
    // debugPrint('iOS: Screenshot attempt detected!');

    // Hiển thị cảnh báo nhỏ (Snack bar)
    // Get.snackbar(
    //   'Cảnh báo Chụp Màn Hình',
    //   'Đã phát hiện hành vi chụp màn hình (iOS).',
    //   backgroundColor: Colors.red,
    //   colorText: Colors.white,
    //   icon: const Icon(Icons.security, color: Colors.white),
    //   duration: const Duration(seconds: 3),
    //   snackPosition: SnackPosition.TOP,
    // );

    _logToBackend('screenshot_ios', {
      'platform': 'iOS',
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ============================================================================
  // Android Implementation (MethodChannel - Tự xây dựng)
  // ============================================================================

  static Future<void> _enableAndroidProtection() async {
    // Gọi native method để bật cờ FLAG_SECURE
    await _androidMethodChannel.invokeMethod('enableProtection');

    // Lắng nghe sự kiện từ Android (chụp/quay màn hình)
    if (!_isListening) {
      _androidEventChannel.receiveBroadcastStream().listen((event) {
        _handleAndroidEvent(event);
      });
      _isListening = true;
    }
  }

  static Future<void> _disableAndroidProtection() async {
    // Gọi native method để tắt cờ FLAG_SECURE
    await _androidMethodChannel.invokeMethod('disableProtection');
  }

  static void _handleAndroidEvent(dynamic event) {
    // debugPrint('Android event received: $event');

    // Trong Android, giá trị trả về thường là boolean/string đơn giản khi bảo vệ được bật/tắt,
    // hoặc có thể là một Map chứa thông tin chi tiết (nếu plugin Kotlin được mở rộng)
    if (event is bool && event == true) {
      // Giả định `true` là một sự kiện chung (như chụp/quay)
      _handleAndroidScreenshot({});
    } else if (event is String) {
      if (event == 'screenshot') {
        _handleAndroidScreenshot({});
      } else if (event == 'recording_started') {
        _handleAndroidRecordingStarted();
      } else if (event == 'recording_stopped') {
        _handleAndroidRecordingStopped();
      }
    } else if (event is Map) {
      // Xử lý sự kiện Map chi tiết (tùy thuộc vào cách bạn implement Kotlin)
      final type = event['type'] as String?;
      switch (type) {
        case 'screenshot':
          _handleAndroidScreenshot(event);
          break;
        case 'recording_started':
          _handleAndroidRecordingStarted();
          break;
        case 'recording_stopped':
          _handleAndroidRecordingStopped();
          break;
        default:
          debugPrint('Unknown event type: $type');
      }
    }
  }

  static void _handleAndroidScreenshot(Map event) {
    // debugPrint('Android: Screenshot detected!');

    // Get.snackbar(
    //   'Cảnh báo Chụp Màn Hình',
    //   'Đã phát hiện chụp màn hình (Android).',
    //   backgroundColor: Colors.red,
    //   colorText: Colors.white,
    //   icon: const Icon(Icons.warning, color: Colors.white),
    //   duration: const Duration(seconds: 3),
    //   snackPosition: SnackPosition.TOP,
    // );

    // _logToBackend('screenshot_android', event);
  }

  static void _handleAndroidRecordingStarted() {
    // debugPrint('Android: Screen recording started!');

    // Hiển thị cảnh báo về việc quay màn hình
    // Get.snackbar(
    //   'Đang ghi màn hình',
    //   'Nội dung đã được bảo vệ khỏi việc ghi hình.',
    //   backgroundColor: Colors.orange,
    //   colorText: Colors.white,
    //   icon: const Icon(Icons.videocam, color: Colors.white),
    //   duration: const Duration(seconds: 5),
    //   snackPosition: SnackPosition.TOP,
    // );

    _logToBackend('recording_started_android', {});
  }

  static void _handleAndroidRecordingStopped() {
    _logToBackend('recording_stopped_android', {});
  }

  // ============================================================================
  // Backend Logging (Hàm ghi log giả định)
  // ============================================================================

  static Future<void> _logToBackend(String eventType, Map data) async {
    try {
      //   debugPrint('Đang ghi log sự kiện: $eventType | Dữ liệu: $data');
      // Logic ghi log lên server sẽ được thêm vào đây
      await Future.delayed(const Duration(milliseconds: 100)); // Giả lập network call
      //   debugPrint('Log thành công!');
    } catch (e) {
      //   debugPrint('Ghi log thất bại: $e');
    }
  }
}
