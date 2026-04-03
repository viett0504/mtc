import 'dart:async';
import 'dart:io';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/user/reset_password_response.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ResetPasswordController extends GetxController {
  static ResetPasswordController get call => Get.find();

  UserRepository get _userRepository => UserRepository.call;

  final UserRepository _userRepo = Injection.locator<UserRepository>();

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  RxnString passwordError = RxnString();
  RxnString confirmPasswordError = RxnString();
  RxBool enableButton = false.obs;

  // Password strength tracking
  RxDouble passwordStrength = 0.0.obs;
  RxString passwordStrengthText = ''.obs;
  Rx<Color> passwordStrengthColor = Colors.grey.obs;

  // Obscure text states
  RxBool obscurePassword = true.obs;
  RxBool obscureConfirmPassword = true.obs;

  // Timer variables
  Timer? countdownTimer;
  RxInt remainingSeconds = 600.obs; // 10 phút = 600 giây
  RxBool isTimeValid = true.obs;

  String? login;
  String? identificationId;
  String? validateCode;
  String? username;
  String? cccd;

  @override
  void onInit() {
    super.onInit();

    // Get username from arguments
    login = Get.arguments?['login'] ?? '';
    identificationId = Get.arguments?['identification_id'] ?? '';
    validateCode = Get.arguments?['validate_code'] ?? '';
    username = Get.arguments?['username'] ?? '';
    cccd = Get.arguments?['cccd'] ?? '';

    // Add listeners
    passwordController.addListener(_validateForm);
    confirmPasswordController.addListener(_validateForm);
    passwordController.addListener(_checkPasswordStrength);

    // Start countdown timer
    startCountdown();
  }

  void startCountdown() {
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        isTimeValid.value = false;
        countdownTimer?.cancel();
      }
    });
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '$minutes phút ${secs.toString().padLeft(2, '0')} giây';
  }

  void _validateForm() {
    final isValid = passwordController.text.trim().isNotEmpty && confirmPasswordController.text.trim().isNotEmpty;

    enableButton.value = isValid;

    // Clear errors when user is typing
    if (passwordController.text.trim().isNotEmpty) {
      passwordError.value = null;
    }
    if (confirmPasswordController.text.trim().isNotEmpty) {
      confirmPasswordError.value = null;
    }
  }

  void _checkPasswordStrength() {
    final password = passwordController.text;
    double strength = 0.0;
    String strengthText = '';
    Color strengthColor = Colors.grey;

    if (password.isEmpty) {
      passwordStrength.value = 0.0;
      passwordStrengthText.value = '';
      passwordStrengthColor.value = Colors.grey;
      return;
    }

    // Calculate strength
    if (password.length >= 6) strength += 0.25;
    if (password.length >= 8) strength += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.2;
    if (RegExp(r'[a-z]').hasMatch(password)) strength += 0.1;
    if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.15;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]').hasMatch(password)) {
      strength += 0.15;
    }

    // Determine label and color
    if (strength <= 0.3) {
      strengthText = 'Yếu';
      strengthColor = Colors.red;
    } else if (strength <= 0.6) {
      strengthText = 'Trung bình';
      strengthColor = Colors.orange;
    } else if (strength <= 0.8) {
      strengthText = 'Khá';
      strengthColor = Colors.blue;
    } else {
      strengthText = 'Mạnh';
      strengthColor = Colors.green;
    }

    passwordStrength.value = strength;
    passwordStrengthText.value = strengthText;
    passwordStrengthColor.value = strengthColor;
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  Future<void> resetPassword(BuildContext context) async {
    // Check if time is still valid
    if (!isTimeValid.value) {
      _showError('Thời gian đổi mật khẩu đã hết. Vui lòng thực hiện lại quy trình.');
      return;
    }

    // ===== VALIDATION INPUT =====

    // 1. Check if fields are empty
    if (passwordController.text.trim().isEmpty) {
      passwordError.value = 'Vui lòng nhập mật khẩu mới';
      return;
    }

    if (confirmPasswordController.text.trim().isEmpty) {
      confirmPasswordError.value = 'Vui lòng xác nhận mật khẩu';
      return;
    }

    // 2. Check password minimum length
    if (passwordController.text.trim().length < 8) {
      passwordError.value = 'Mật khẩu phải có ít nhất 8 ký tự';
      return;
    }

    // 3. Check if passwords match
    if (passwordController.text.trim() != confirmPasswordController.text.trim()) {
      passwordError.value = 'Mật khẩu không khớp';
      confirmPasswordError.value = 'Mật khẩu không khớp';
      return;
    }

    // 4. Check password strength
    final passwordValidation = _validatePasswordStrength(passwordController.text.trim());
    if (!passwordValidation['isValid']) {
      passwordError.value = passwordValidation['message'];
      return;
    }
    passwordError.value = null;
    confirmPasswordError.value = null;

    try {
      EasyLoading.show(
        maskType: EasyLoadingMaskType.black,
        dismissOnTap: false,
      );

      final ResetPasswordResponse response = await _userRepo.resetPassword(
        validateCode: validateCode!,
        newPassword: passwordController.text.trim(),
      );
      EasyLoading.dismiss();

      if (response.isSuccess) {
        EasyLoading.showSuccess(
          response.message ?? 'Đổi mật khẩu thành công',
          duration: const Duration(seconds: 2),
        );

        await Future.delayed(const Duration(milliseconds: 800));
        Get.offAllNamed(Routes.login);
        return;
      }
      _showError(response.message ?? 'Yêu cầu đổi mật khẩu không hợp lệ');
    } catch (e, stack) {
      EasyLoading.dismiss();
      debugPrintStack(stackTrace: stack);
      EasyLoading.showError(
        'Không thể kết nối máy chủ\nVui lòng thử lại',
        duration: const Duration(seconds: 3),
      );
    }
  }

  Map<String, dynamic> _validatePasswordStrength(String password) {
    if (password.length < 8) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 8 ký tự'};
    }

    if (!password.contains(RegExp(r'[a-z]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 chữ thường (a-z)'};
    }

    if (!password.contains(RegExp(r'[A-Z]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 chữ hoa (A-Z)'};
    }

    if (!password.contains(RegExp(r'[0-9]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 chữ số (0-9)'};
    }

    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 ký tự đặc biệt (!@#\$%...)'};
    }

    return {'isValid': true, 'message': ''};
  }

  void _showError(String message) {
    if (Get.isSnackbarOpen == false) {
      Get.snackbar(
        'Lỗi',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black.withValues(alpha: 0.6),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: Colors.white, size: 24),
        boxShadows: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );
    }
  }

  @override
  void onClose() {
    countdownTimer?.cancel();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
