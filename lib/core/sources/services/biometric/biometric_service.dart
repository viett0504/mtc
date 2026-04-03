// ============================================================================
// FILE: lib/services/biometric_service.dart
// ============================================================================

import 'dart:io';
import 'package:base_getx/core/sources/services/biometric/auth_error.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_auth.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_status.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

/// Exception cho các lỗi sinh trắc học
class BiometricException implements Exception {
  final BiometricErrorType type;
  final String message;
  final String? actionMessage; // Thông báo hành động cần làm
  final dynamic originalError;

  BiometricException({
    required this.type,
    required this.message,
    this.actionMessage,
    this.originalError,
  });

  @override
  String toString() => message;
}

/// Service quản lý xác thực sinh trắc học cho iOS và Android
class BiometricService {
  final LocalAuthentication _auth;

  BiometricService({LocalAuthentication? auth}) : _auth = auth ?? LocalAuthentication();

  // =========================================================================
  // KIỂM TRA CHI TIẾT THEO PLATFORM
  // =========================================================================

  /// Kiểm tra trạng thái sinh trắc học chi tiết
  Future<BiometricStatus> checkStatus() async {
    try {
      // 1. Kiểm tra thiết bị có hỗ trợ không
      final bool isSupported = await _auth.isDeviceSupported();
      if (!isSupported) {
        return _buildNotSupportedStatus();
      }

      // 2. Kiểm tra có thể check biometrics không
      final bool canCheck = await _auth.canCheckBiometrics;

      // 3. Lấy danh sách loại sinh trắc học có sẵn
      final List<BiometricType> availableBiometrics = await _auth.getAvailableBiometrics();

      // 4. Xử lý theo platform
      if (Platform.isAndroid) {
        return _checkAndroidBiometric(canCheck, availableBiometrics);
      } else if (Platform.isIOS) {
        return _checkIOSBiometric(canCheck, availableBiometrics);
      } else {
        return _buildNotSupportedStatus();
      }
    } catch (e) {
      return BiometricStatus(
        type: BiometricAuthType.notSupported,
        isHardwareAvailable: false,
        isEnrolledInSettings: false,
        message: 'Lỗi khi kiểm tra sinh trắc học',
        instructionMessage: 'Đã xảy ra lỗi: ${e.toString()}',
      );
    }
  }

  /// Kiểm tra Android - Chỉ hỗ trợ vân tay
  BiometricStatus _checkAndroidBiometric(
    bool canCheck,
    List<BiometricType> availableTypes,
  ) {
    // Kiểm tra có phần cứng vân tay không
    final hasFingerprint =
        availableTypes.contains(BiometricType.fingerprint) || availableTypes.contains(BiometricType.strong);

    // TRƯỜNG HỢP 1: Không có phần cứng vân tay
    if (!hasFingerprint) {
      return BiometricStatus(
        type: BiometricAuthType.notSupported,
        isHardwareAvailable: false,
        isEnrolledInSettings: false,
        message: 'Thiết bị Android này không hỗ trợ cảm biến vân tay',
        instructionMessage: 'Thiết bị của bạn không có cảm biến vân tay.\n\n',
      );
    }

    // TRƯỜNG HỢP 2: Có phần cứng nhưng chưa đăng ký/bật vân tay
    if (!canCheck || availableTypes.isEmpty) {
      return BiometricStatus(
        type: BiometricAuthType.notEnrolled,
        isHardwareAvailable: true,
        isEnrolledInSettings: false,
        message: 'Chưa thiết lập vân tay trong Cài đặt',
        instructionMessage: 'Vui lòng thiết lập vân tay:\n\n'
            '1. Mở Cài đặt\n'
            '2. Vào Bảo mật > Vân tay\n'
            '3. Thêm ít nhất một vân tay\n'
            '4. Quay lại ứng dụng để sử dụng',
        availableTypes: availableTypes,
      );
    }

    // TRƯỜNG HỢP 3: Có phần cứng VÀ đã bật vân tay
    return BiometricStatus(
      type: BiometricAuthType.fingerprint,
      isHardwareAvailable: true,
      isEnrolledInSettings: true,
      message: 'Vân tay đã sẵn sàng sử dụng',
      instructionMessage: 'Đặt ngón tay lên cảm biến vân tay để xác thực',
      availableTypes: availableTypes,
    );
  }

  /// Kiểm tra iOS - Hỗ trợ Face ID hoặc Touch ID
  BiometricStatus _checkIOSBiometric(
    bool canCheck,
    List<BiometricType> availableTypes,
  ) {
    // Xác định loại sinh trắc học của iOS
    final hasFaceID = availableTypes.contains(BiometricType.face);
    final hasTouchID = availableTypes.contains(BiometricType.fingerprint);

    // TRƯỜNG HỢP 1: Không có sinh trắc học nào
    if (!hasFaceID && !hasTouchID) {
      return BiometricStatus(
        type: BiometricAuthType.notSupported,
        isHardwareAvailable: false,
        isEnrolledInSettings: false,
        message: 'Thiết bị iOS này không hỗ trợ Face ID hoặc Touch ID',
        instructionMessage: 'Thiết bị của bạn không hỗ trợ sinh trắc học.\n\n',
      );
    }

    // Xác định loại chính
    final BiometricAuthType primaryType = hasFaceID ? BiometricAuthType.faceID : BiometricAuthType.touchID;
    final String typeName = hasFaceID ? 'Face ID' : 'Touch ID';

    // TRƯỜNG HỢP 2: Có phần cứng nhưng chưa đăng ký/bật
    if (!canCheck || availableTypes.isEmpty) {
      return BiometricStatus(
        type: BiometricAuthType.notEnrolled,
        isHardwareAvailable: true,
        isEnrolledInSettings: false,
        message: 'Chưa thiết lập $typeName trong Cài đặt',
        instructionMessage: hasFaceID
            ? '⚙️ Vui lòng thiết lập Face ID:\n\n'
                '1. Mở Cài đặt\n'
                '2. Vào Face ID & Mật mã\n'
                '3. Nhấn "Thiết lập Face ID"\n'
                '4. Làm theo hướng dẫn để quét khuôn mặt\n'
                '5. Quay lại ứng dụng để sử dụng'
            : '⚙️ Vui lòng thiết lập Touch ID:\n\n'
                '1. Mở Cài đặt\n'
                '2. Vào Touch ID & Mật mã\n'
                '3. Nhấn "Thêm vân tay"\n'
                '4. Đặt ngón tay lên nút Home nhiều lần\n'
                '5. Quay lại ứng dụng để sử dụng',
        availableTypes: availableTypes,
      );
    }

    // TRƯỜNG HỢP 3: Có phần cứng VÀ đã bật
    return BiometricStatus(
      type: primaryType,
      isHardwareAvailable: true,
      isEnrolledInSettings: true,
      message: '$typeName đã sẵn sàng sử dụng',
      instructionMessage: hasFaceID ? 'Nhìn vào camera để xác thực' : 'Đặt ngón tay lên nút Home để xác thực',
      availableTypes: availableTypes,
    );
  }

  /// Status khi không hỗ trợ
  BiometricStatus _buildNotSupportedStatus() {
    return BiometricStatus(
      type: BiometricAuthType.notSupported,
      isHardwareAvailable: false,
      isEnrolledInSettings: false,
      message: 'Thiết bị không hỗ trợ sinh trắc học',
      instructionMessage: 'Thiết bị của bạn không hỗ trợ xác thực sinh trắc học.\n\n'
          
    );
  }

  // =========================================================================
  // KIỂM TRA NHANH
  // =========================================================================

  /// Kiểm tra nhanh có thể xác thực không
  Future<bool> canAuthenticate() async {
    final status = await checkStatus();
    return status.canAuthenticate;
  }

  /// Kiểm tra có phần cứng không
  Future<bool> hasHardware() async {
    final status = await checkStatus();
    return status.isHardwareAvailable;
  }

  /// Kiểm tra đã bật trong Cài đặt chưa
  Future<bool> isEnrolledInSettings() async {
    final status = await checkStatus();
    return status.isEnrolledInSettings;
  }

  // =========================================================================
  // XÁC THỰC SINH TRẮC HỌC
  // =========================================================================

  /// Xác thực bằng sinh trắc học với kiểm tra trước
  ///
  /// QUAN TRỌNG: Phải gọi checkStatus() TRƯỚC để tránh crash trên iOS!
  Future<bool> authenticate({
    required String localizedReason,
    bool useErrorDialogs = true,
    bool stickyAuth = true,
    bool biometricOnly = true,
  }) async {
    try {
      // BƯỚC 1: Kiểm tra khả năng sử dụng TRƯỚC (không trigger Face ID prompt)
      final bool isSupported = await _auth.isDeviceSupported();
      if (!isSupported) {
        throw BiometricException(
          type: BiometricErrorType.hardwareNotAvailable,
          message: 'Thiết bị không hỗ trợ sinh trắc học',
          actionMessage: 'Vui lòng sử dụng mật khẩu để đăng nhập.',
        );
      }

      // BƯỚC 2: Kiểm tra canCheckBiometrics (iOS cần check này trước)
      final bool canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) {
        throw BiometricException(
          type: BiometricErrorType.notEnrolledInSettings,
          message: 'Chưa thiết lập sinh trắc học trong Cài đặt',
          actionMessage: Platform.isIOS
              ? 'Vui lòng:\n1. Mở Cài đặt\n2. Vào Face ID & Mật mã\n3. Thiết lập sinh trắc học'
              : 'Vui lòng:\n1. Mở Cài đặt\n2. Vào Bảo mật > Vân tay\n3. Thêm vân tay',
        );
      }

      // BƯỚC 3: Kiểm tra có sinh trắc học đã đăng ký
      final List<BiometricType> availableBiometrics = await _auth.getAvailableBiometrics();

      if (availableBiometrics.isEmpty) {
        throw BiometricException(
          type: BiometricErrorType.notEnrolledInSettings,
          message: 'Chưa đăng ký sinh trắc học nào',
          actionMessage: Platform.isIOS
              ? 'Vui lòng thiết lập Face ID hoặc Touch ID trong Cài đặt'
              : 'Vui lòng thêm vân tay trong Cài đặt',
        );
      }

      // BƯỚC 4: Xác định loại sinh trắc học để hiển thị message phù hợp
      final BiometricAuthType authType = Platform.isIOS
          ? (availableBiometrics.contains(BiometricType.face) ? BiometricAuthType.faceID : BiometricAuthType.touchID)
          : BiometricAuthType.fingerprint;

      // BƯỚC 5: BÂY GIỜ MỚI thực hiện xác thực (iOS sẽ hiển thị Face ID prompt)
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: localizedReason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: biometricOnly,
        ),
        authMessages: _buildAuthMessages(authType),
      );

      return didAuthenticate;
    } on PlatformException catch (e) {
      throw _handlePlatformException(e);
    } on BiometricException {
      rethrow;
    } catch (e) {
      throw BiometricException(
        type: BiometricErrorType.unknown,
        message: 'Lỗi xác thực: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Xác thực với fallback sang mật khẩu thiết bị
  Future<bool> authenticateWithDeviceCredentials({
    required String localizedReason,
  }) async {
    return await authenticate(
      localizedReason: localizedReason,
      biometricOnly: false,
      useErrorDialogs: true,
      stickyAuth: true,
    );
  }

  // =========================================================================
  // AUTH MESSAGES THEO PLATFORM
  // =========================================================================

  List<AuthMessages> _buildAuthMessages(BiometricAuthType type) {
    if (Platform.isAndroid) {
      return const <AuthMessages>[
        AndroidAuthMessages(
          signInTitle: 'Xác thực vân tay',
          cancelButton: 'Hủy',
          deviceCredentialsRequiredTitle: 'Yêu cầu xác thực',
          deviceCredentialsSetupDescription: 'Vui lòng thiết lập vân tay trong Cài đặt',
          goToSettingsButton: 'Mở Cài đặt',
          goToSettingsDescription:
              'Vân tay chưa được thiết lập. Vui lòng vào Cài đặt > Bảo mật > Vân tay để thiết lập.',
          biometricHint: 'Đặt ngón tay lên cảm biến',
          biometricNotRecognized: 'Không nhận diện được. Vui lòng thử lại.',
          biometricRequiredTitle: 'Yêu cầu vân tay',
          biometricSuccess: 'Xác thực thành công',
        ),
      ];
    } else {
      // iOS - messages sẽ tự động theo loại (Face ID / Touch ID)
      return const <AuthMessages>[];
    }
  }

  // =========================================================================
  // XỬ LÝ LỖI
  // =========================================================================

  BiometricException _handlePlatformException(PlatformException e) {
    final String code = e.code.toLowerCase();
    final String message = e.message?.toLowerCase() ?? '';

    // Not enrolled / Not available
    if (code.contains('notenrolled') ||
        code.contains('not_enrolled') ||
        code.contains('notavailable') ||
        message.contains('not enrolled') ||
        message.contains('no fingerprint enrolled') ||
        message.contains('no face enrolled')) {
      final instructionMsg = Platform.isAndroid
          ? '⚙️ Vui lòng:\n1. Mở Cài đặt\n2. Vào Bảo mật > Vân tay\n3. Thêm vân tay'
          : '⚙️ Vui lòng:\n1. Mở Cài đặt\n2. Vào Face ID & Mật mã\n3. Thiết lập sinh trắc học';

      return BiometricException(
        type: BiometricErrorType.notEnrolledInSettings,
        message: Platform.isAndroid
            ? 'Chưa thiết lập vân tay trong Cài đặt'
            : 'Chưa thiết lập Face ID/Touch ID trong Cài đặt',
        actionMessage: instructionMsg,
        originalError: e,
      );
    }

    // Locked out permanently
    if (code.contains('lockedout') && code.contains('permanent')) {
      return BiometricException(
        type: BiometricErrorType.permanentlyLockedOut,
        message: 'Sinh trắc học bị khóa vĩnh viễn do nhập sai quá nhiều lần',
        actionMessage: '🔒 Vui lòng sử dụng mật khẩu để đăng nhập.',
        originalError: e,
      );
    }

    // Locked out temporarily
    if (code.contains('lockedout')) {
      return BiometricException(
        type: BiometricErrorType.lockedOut,
        message: 'Sinh trắc học tạm thời bị khóa do nhập sai nhiều lần',
        actionMessage: '⏱️ Vui lòng thử lại sau 30 giây hoặc sử dụng mật khẩu.',
        originalError: e,
      );
    }

    // User canceled
    if (code.contains('cancel') ||
        code.contains('user_cancel') ||
        code.contains('authenticationcanceled') ||
        message.contains('cancel')) {
      return BiometricException(
        type: BiometricErrorType.userCanceled,
        message: 'Xác thực bị hủy bởi người dùng',
        originalError: e,
      );
    }

    // Passcode not set
    if (code.contains('passcodenotset') || code.contains('passcode_not_set')) {
      return BiometricException(
        type: BiometricErrorType.passcodeNotSet,
        message: 'Chưa thiết lập mật khẩu thiết bị',
        actionMessage: '⚙️ Vui lòng thiết lập mật khẩu/PIN trong Cài đặt thiết bị.',
        originalError: e,
      );
    }

    // Not recognized
    if (code.contains('notrecognized') || message.contains('not recognized')) {
      return BiometricException(
        type: BiometricErrorType.biometricNotRecognized,
        message: 'Không nhận diện được sinh trắc học',
        actionMessage: 'Vui lòng thử lại hoặc sử dụng mật khẩu.',
        originalError: e,
      );
    }

    // No hardware / Not supported
    if (code.contains('nohardware') || code.contains('no_hardware') || code.contains('nosuchmethod')) {
      return BiometricException(
        type: BiometricErrorType.hardwareNotAvailable,
        message: 'Thiết bị không có phần cứng sinh trắc học',
        actionMessage: '❌ Vui lòng sử dụng mật khẩu để đăng nhập.',
        originalError: e,
      );
    }

    // Unknown error
    return BiometricException(
      type: BiometricErrorType.unknown,
      message: 'Lỗi sinh trắc học: ${e.message ?? e.code}',
      actionMessage: 'Vui lòng thử lại hoặc sử dụng mật khẩu.',
      originalError: e,
    );
  }

  // =========================================================================
  // STOP XÁC THỰC
  // =========================================================================

  /// Dừng xác thực đang chạy
  Future<void> stopAuthentication() async {
    try {
      await _auth.stopAuthentication();
    } catch (e) {
      // Ignore errors when stopping
    }
  }
}

// ============================================================================
// EXTENSION METHODS
// ============================================================================

extension BiometricAuthTypeExtension on BiometricAuthType {
  String get displayName {
    switch (this) {
      case BiometricAuthType.faceID:
        return 'Face ID';
      case BiometricAuthType.touchID:
        return 'Touch ID';
      case BiometricAuthType.fingerprint:
        return 'Vân tay';
      case BiometricAuthType.notSupported:
        return 'Không hỗ trợ';
      case BiometricAuthType.notEnrolled:
        return 'Chưa thiết lập';
    }
  }

  String get icon {
    switch (this) {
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
}
