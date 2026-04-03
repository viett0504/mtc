import 'package:base_getx/core/sources/services/biometric/biometric_auth.dart';
import 'package:local_auth/local_auth.dart';

/// Trạng thái sinh trắc học của thiết bị
class BiometricStatus {
  final BiometricAuthType type;
  final bool isHardwareAvailable; // Có phần cứng không
  final bool isEnrolledInSettings; // Đã bật trong Cài đặt chưa
  final String message;
  final String instructionMessage; // Hướng dẫn nếu chưa bật
  final List<BiometricType> availableTypes;

  BiometricStatus({
    required this.type,
    required this.isHardwareAvailable,
    required this.isEnrolledInSettings,
    required this.message,
    required this.instructionMessage,
    this.availableTypes = const [],
  });

  /// Có thể xác thực được không (có phần cứng VÀ đã bật)
  bool get canAuthenticate => isHardwareAvailable && isEnrolledInSettings;

  /// Tên hiển thị của loại sinh trắc học
  String get displayName {
    switch (type) {
      case BiometricAuthType.faceID:
        return 'FACE_ID';
      case BiometricAuthType.touchID:
        return 'TOUCH_ID';
      case BiometricAuthType.fingerprint:
        return 'FINGERPRINT';
      case BiometricAuthType.notSupported:
        return 'NOT_SUPPORTED';
      case BiometricAuthType.notEnrolled:
        return 'NOT_ENROLLED';
    }
  }

  /// Icon phù hợp
  String get icon {
    switch (type) {
      case BiometricAuthType.faceID:
        return '👤';
      case BiometricAuthType.touchID:
      case BiometricAuthType.fingerprint:
        return '👆';
      case BiometricAuthType.notSupported:
      case BiometricAuthType.notEnrolled:
        return '❌';
    }
  }

  @override
  String toString() => 'BiometricStatus('
      'type: $type, '
      'hardware: $isHardwareAvailable, '
      'enrolled: $isEnrolledInSettings, '
      'canAuth: $canAuthenticate'
      ')';
}
