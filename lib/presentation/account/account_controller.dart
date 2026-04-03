import 'dart:convert';
import 'dart:typed_data';
import 'package:base_getx/common/widget/error_popup.dart';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/core/sources/services/biometric/auth_error.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_auth.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_service.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_status.dart';
import 'package:base_getx/presentation/time_keeping/controllers/timesheet_controller.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AccountController extends GetxController {
  static AccountController get call => Get.find();

  // ==================== REPOSITORIES & SERVICES ====================
  PreferenceSource get _preferenceSource => Injection.locator<PreferenceSource>();
  UserRepository get _userRepository => UserRepository.call;
  PreferenceSource get dbSelect => Injection.locator<PreferenceSource>();
  final BiometricService _biometricService = BiometricService();

  // ==================== STATE MANAGEMENT ====================
  final _user = User().obs;
  final _userLogin = UserLogin().obs;
  final _versionName = RxString('');
  final _registerFace = false.obs;
  final userImgBytes = Rxn<Uint8List>();

  // Biometric states
  final isAndroidPlatform = true.obs;
  final isIOSPlatform = true.obs;
  final isBiometricEnabled = false.obs;
  final isCheckingBiometric = false.obs;

  // Loading states
  final isLoadingUserInfo = false.obs;
  final hasLoadedInitialData = false.obs;

  // ==================== GETTERS ====================
  User get user => _user.value;
  UserLogin get userLogin => _userLogin.value;
  String get versionName => _versionName.value;
  bool get registerFace => _registerFace.value;

  // ==================== LIFECYCLE ====================
  @override
  void onInit() {
    super.onInit();
    _initializeAccount();
  }

  @override
  void onReady() {
    super.onReady();
    _loadUserData();
  }

  // ==================== INITIALIZATION ====================
  /// Khởi tạo dữ liệu song song
  Future<void> _initializeAccount() async {
    try {
      // Load các thông tin cơ bản song song
      await Future.wait(
        [
          _loadVersion(),
          _loadBiometricSetting(),
          _detectPlatform(),
        ],
        eagerError: false,
      );

      debugPrint(' Account initialized successfully');
    } catch (e) {
      debugPrint(' Error initializing account: $e');
    }
  }

  /// Load user data từ repository
  Future<void> _loadUserData() async {
    if (hasLoadedInitialData.value) return;

    try {
      // Load userLogin từ cached data
      _userLogin.value = UserLogin.userLoginFromJson(_userRepository.userLogin);
      _registerFace.value = _userLogin.value.registerFace ?? false;

      // Load user info từ API
      await getUserInfo();

      hasLoadedInitialData.value = true;
      debugPrint(' User data loaded successfully');
    } catch (e) {
      debugPrint(' Error loading user data: $e');
    }
  }

  // ==================== USER INFO ====================
  /// Lấy thông tin user từ API
  Future<void> getUserInfo() async {
    if (isLoadingUserInfo.value) return;

    try {
      isLoadingUserInfo.value = true;
      _user.value = await _userRepository.getUserInfo();
      
      if (_user.value.image1920 != null && _user.value.image1920!.isNotEmpty) {
        try {
          userImgBytes.value = base64Decode(_user.value.image1920!);
        } catch (e) {
          userImgBytes.value = null;
        }
      } else {
        userImgBytes.value = null;
      }
    //   debugPrint('User info fetched: ${_user.value.name}');

    
    } catch (e) {
      debugPrint('Error fetching user info: $e');
      //   _showError('Không thể tải thông tin người dùng');
    } finally {
      isLoadingUserInfo.value = false;
    }
  }

  /// Refresh tất cả user data
  Future<void> refreshUserData() async {
    await Future.wait(
      [
        getUserInfo(),
        _loadVersion(),
      ],
      eagerError: false,
    );
  }

  // ==================== VERSION INFO ====================
  Future<void> _loadVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      _versionName.value = "${packageInfo.version} - ${packageInfo.buildNumber}";
      debugPrint('Version loaded: ${_versionName.value}');
    } catch (e) {
      debugPrint(' Error loading version: $e');
      _versionName.value = "Unknown";
    }
  }

  // ==================== PLATFORM DETECTION ====================
  Future<void> _detectPlatform() async {
    try {
      // TODO: Implement platform detection
      // final platform = await _biometricService.getPlatform();
      // isAndroidPlatform.value = platform == 'android';
      // isIOSPlatform.value = platform == 'ios';

      debugPrint(' Platform detected');
    } catch (e) {
      debugPrint(' Error detecting platform: $e');
    }
  }

  // ==================== LOGOUT ====================
  Future<void> logout() async {
    try {
      // Clear user session
      await _userRepository.setLoginState(false);
      await _userRepository.setAccessToken('');
      await _preferenceSource.clearOnLogout();

      // Clear controllers cache
      if (Get.isRegistered<TimeKeepingController>()) {
        Get.find<TimeKeepingController>().clearCache();
      }

      // Navigate to login
      Get.back(); // Close dialog
      Get.offAllNamed(Routes.login);

      debugPrint(' Logout successful');
    } catch (e) {
      debugPrint(' Logout error: $e');
      showErrorDialog("Có lỗi khi đăng xuất!");
    }
  }

  // ==================== BIOMETRIC AUTHENTICATION ====================

  /// Toggle biometric authentication
  Future<void> toggleBiometric(bool value) async {
    if (isCheckingBiometric.value) return;

    isBiometricEnabled.value = value;

    if (!value) {
      await _disableBiometric();
      return;
    }

    await _enableBiometric();
  }

  /// Enable biometric authentication
  Future<void> _enableBiometric() async {
    try {
      isCheckingBiometric.value = true;

      // Kiểm tra khả năng sử dụng biometric
      final BiometricStatus status = await _biometricService.checkStatus();

      if (!status.canAuthenticate) {
        _handleCannotAuthenticate(status);
        return;
      }

      // Xác thực người dùng
      final bool authenticated = await _authenticateUser(status);

      if (!authenticated) {
        isBiometricEnabled.value = false;
        return;
      }

      // Lưu setting
      await _saveBiometricSetting(true);
      isBiometricEnabled.value = true;
      _showSuccess('Đã bật sinh trắc học thành công');
    } on BiometricException catch (e) {
      _handleBiometricException(e);
    } catch (e) {
      isBiometricEnabled.value = false;
      _showError('Có lỗi xảy ra. Vui lòng thử lại');
    } finally {
      isCheckingBiometric.value = false;
    }
  }

  /// Disable biometric authentication
  Future<void> _disableBiometric() async {
    try {
      await _clearBiometricData();
      await _saveBiometricSetting(false);

      isBiometricEnabled.value = false;

      Get.showSnackbar(
        GetSnackBar(
          message: 'Đã tắt sinh trắc học',
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          backgroundColor: Colors.orange.withOpacity(0.9),
          snackPosition: SnackPosition.BOTTOM,
        ),
      );

      debugPrint(' Biometric disabled');
    } catch (e) {
      debugPrint(' Error disabling biometric: $e');
      //   _showError('Lỗi khi tắt sinh trắc học');
    }
  }

  /// Load biometric setting from storage
  Future<void> _loadBiometricSetting() async {
    try {
      // TODO: Load từ SharedPreferences/Secure Storage
      const enabled = false; // Default value

      //   if (enabled) {
      // final canAuth = await _biometricService.canAuthenticate();
      // isBiometricEnabled.value = canAuth;

      // if (!canAuth) {
      //   await _saveBiometricSetting(false);
      // }
      //   }

      debugPrint('Biometric setting loaded: $enabled');
    } catch (e) {
      debugPrint('Error loading biometric setting: $e');
      isBiometricEnabled.value = false;
    }
  }

  /// Save biometric setting to storage
  Future<void> _saveBiometricSetting(bool enabled) async {
    try {
      // TODO: Save to SharedPreferences/Secure Storage
      // await _preferenceSource.setBiometricEnabled(enabled);
      debugPrint(' Biometric setting saved: $enabled');
    } catch (e) {
      debugPrint(' Error saving biometric setting: $e');
    }
  }

  /// Clear biometric credentials
  Future<void> _clearBiometricData() async {
    try {
      // TODO: Clear stored credentials
      // await _secureStorage.delete(key: 'biometric_token');
      debugPrint('Biometric data cleared');
    } catch (e) {
      debugPrint(' Error clearing biometric data: $e');
    }
  }

  // ==================== BIOMETRIC HELPERS ====================

  /// Handle cases where biometric cannot be used
  void _handleCannotAuthenticate(BiometricStatus status) {
    isBiometricEnabled.value = false;

    switch (status.type) {
      case BiometricAuthType.notSupported:
        _showError('Thiết bị không hỗ trợ chức năng này');
        break;

      case BiometricAuthType.notEnrolled:
        _showError('Chưa thiết lập sinh trắc học. Vui lòng thiết lập trong Cài đặt.');
        break;

      default:
        _showError('Không thể sử dụng ${status.message}');
    }
  }

  /// Authenticate user with biometric
  Future<bool> _authenticateUser(BiometricStatus status) async {
    try {
      final String reason = _getAuthenticationReason(status.type);

      return await _biometricService.authenticate(
        localizedReason: reason,
        useErrorDialogs: true,
        stickyAuth: true,
        biometricOnly: true,
      );
    } on BiometricException catch (e) {
      _handleBiometricException(e);
      return false;
    } catch (e) {
      _showError('Lỗi xác thực. Vui lòng thử lại');
      return false;
    }
  }

  /// Get authentication reason text based on biometric type
  String _getAuthenticationReason(BiometricAuthType type) {
    switch (type) {
      case BiometricAuthType.faceID:
        return 'Xác thực bằng Face ID để bật đăng nhập nhanh';
      case BiometricAuthType.touchID:
        return 'Xác thực bằng Touch ID để bật đăng nhập nhanh';
      case BiometricAuthType.fingerprint:
        return 'Xác thực bằng vân tay để bật đăng nhập nhanh';
      default:
        return 'Xác thực để bật đăng nhập nhanh';
    }
  }

  /// Handle biometric exceptions
  void _handleBiometricException(BiometricException e) {
    if (e.type != BiometricErrorType.userCanceled) {
      isBiometricEnabled.value = false;
    }

    switch (e.type) {
      case BiometricErrorType.userCanceled:
        return; // Do nothing

      case BiometricErrorType.biometricNotRecognized:
        _showError('Không nhận diện được. Vui lòng thử lại');
        break;

      case BiometricErrorType.lockedOut:
        _showError('Tạm thời bị khóa. Vui lòng thử lại sau 30 giây');
        break;

      case BiometricErrorType.permanentlyLockedOut:
        _showError('Bị khóa. Vui lòng mở khóa thiết bị và thử lại');
        break;

      default:
        _showError('Thiết bị không hỗ trợ chức năng này');
    }
  }

  // ==================== UI FEEDBACK ====================

  void _showSuccess(String message) {
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        backgroundColor: const Color(0xFF4CAF50),
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_outline,
            color: Colors.white,
            size: 24,
          ),
        ),
        snackPosition: SnackPosition.TOP,
        animationDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _showError(String message) {
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        backgroundColor: const Color(0xFFF44336),
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.error_outline,
            color: Colors.white,
            size: 24,
          ),
        ),
        snackPosition: SnackPosition.TOP,
        animationDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  // ==================== CLEANUP ====================
  @override
  void onClose() {
    // Cleanup resources if needed
    // debugPrint('🧹 AccountController disposed');
    super.onClose();
  }
}
