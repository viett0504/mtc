import 'dart:async';
import 'dart:io';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/core/sources/services/biometric/flutter_secure_storage.dart';
import 'package:base_getx/presentation/account/account_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ChangePasswordController extends GetxController {
  static ChangePasswordController get call => Get.find();

  UserRepository get _userRepository => UserRepository.call;
  PreferenceSource get _preferenceSource => Injection.locator<PreferenceSource>();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  RxnString currentPasswordError = RxnString();
  RxnString newPasswordError = RxnString();
  RxnString confirmPasswordError = RxnString();
  RxBool enableButton = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Lắng nghe thay đổi
    currentPasswordController.addListener(_validateForm);
    newPasswordController.addListener(_validateForm);
    confirmPasswordController.addListener(_validateForm);
  }

  void _validateForm() {
    final isValid = currentPasswordController.text.trim().isNotEmpty &&
        newPasswordController.text.trim().isNotEmpty &&
        confirmPasswordController.text.trim().isNotEmpty;

    enableButton.value = isValid;

    // Clear error khi user đang nhập
    if (currentPasswordController.text.trim().isNotEmpty) {
      currentPasswordError.value = null;
    }
    if (newPasswordController.text.trim().isNotEmpty) {
      newPasswordError.value = null;
    }
    if (confirmPasswordController.text.trim().isNotEmpty) {
      confirmPasswordError.value = null;
    }
  }

  Future<void> changePassword(BuildContext context) async {
    // ===== VALIDATION INPUT =====

    // 1. Kiểm tra các trường có trống không
    if (currentPasswordController.text.trim().isEmpty) {
      currentPasswordError.value = 'Vui lòng nhập mật khẩu hiện tại';
      return;
    }

    if (newPasswordController.text.trim().isEmpty) {
      newPasswordError.value = 'Vui lòng nhập mật khẩu mới';
      return;
    }

    if (confirmPasswordController.text.trim().isEmpty) {
      confirmPasswordError.value = 'Vui lòng xác nhận mật khẩu mới';
      return;
    }

    // 2. Kiểm tra độ dài mật khẩu mới (tối thiểu 8 ký tự)
    if (newPasswordController.text.trim().length < 8) {
      newPasswordError.value = 'Mật khẩu mới phải có ít nhất 8 ký tự';
      return;
    }

    // 3. Kiểm tra mật khẩu mới không được trùng mật khẩu cũ
    if (newPasswordController.text.trim() == currentPasswordController.text.trim()) {
      newPasswordError.value = 'Mật khẩu mới không được trùng mật khẩu cũ';
      return;
    }

    // 4. Kiểm tra mật khẩu mới và xác nhận có khớp không
    if (newPasswordController.text.trim() != confirmPasswordController.text.trim()) {
      newPasswordError.value = 'Mật khẩu không khớp';
      confirmPasswordError.value = 'Mật khẩu không khớp';
      return;
    }

    // 5. Kiểm tra độ mạnh của mật khẩu
    final passwordValidation = _validatePasswordStrength(newPasswordController.text.trim());
    if (!passwordValidation['isValid']) {
      newPasswordError.value = passwordValidation['message'];
      return;
    }

    // ===== CLEAR ERRORS TRƯỚC KHI GỌI API =====
    currentPasswordError.value = null;
    newPasswordError.value = null;
    confirmPasswordError.value = null;

    try {
      if (EasyLoading.instance.w != null) {
        EasyLoading.show(
          maskType: EasyLoadingMaskType.black,
          dismissOnTap: false,
        );
      }

      var data = await _userRepository.changePassword(
        currentPassword: currentPasswordController.text.trim(),
        newPassword: newPasswordController.text.trim(),
        confirmPassword: confirmPasswordController.text.trim(),
        db: AppConstants.db,
      );

      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }

      if (data is Map<String, dynamic>) {
        final type = data['type']?.toString() ?? '';
        final message = data['message']?.toString() ?? '';

        if (type == 'Success' || type.toLowerCase() == 'success') {
          if (EasyLoading.instance.w != null) {
            await EasyLoading.showSuccess(
              'Đổi mật khẩu thành công \nđăng nhập lại để tiếp tục',
              duration: const Duration(seconds: 2),
            );
          }

          // Clear các controller
          currentPasswordController.clear();
          newPasswordController.clear();
          confirmPasswordController.clear();

          if (Get.isRegistered<AccountController>()) {
            await AccountController.call.logout();
            await SecureStorageService.instance.deleteCredentials();
          } else {
            // Nếu chưa register, đóng màn hình bình thường
            if (context.mounted) {
              Navigator.of(context).pop(true);
            }
          }
        } else {
          _handleServerError(type, message);
        }
      } else {
        if (EasyLoading.instance.w != null) {
          EasyLoading.showError('Phản hồi từ máy chủ không hợp lệ');
        }
      }
    } on DioException catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
      _handleDioException(e);
    } on SocketException catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError(
          'Không có kết nối mạng\nVui lòng kiểm tra lại',
          duration: const Duration(seconds: 3),
        );
      }
    } on TimeoutException catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError(
          'Yêu cầu quá thời gian chờ\nVui lòng thử lại',
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      // Lỗi không xác định
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError(
          'Đã có lỗi xảy ra\nVui lòng thử lại sau',
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  // ===== HELPER METHODS =====

  /// Kiểm tra độ mạnh mật khẩu: 8+ ký tự, chữ hoa, chữ thường, số, ký tự đặc biệt
  Map<String, dynamic> _validatePasswordStrength(String password) {
    // Kiểm tra độ dài
    if (password.length < 8) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 8 ký tự'};
    }

    // Kiểm tra chữ thường
    if (!password.contains(RegExp(r'[a-z]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 chữ thường (a-z)'};
    }

    // Kiểm tra chữ hoa
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 chữ hoa (A-Z)'};
    }

    // Kiểm tra số
    if (!password.contains(RegExp(r'[0-9]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 chữ số (0-9)'};
    }

    // Kiểm tra ký tự đặc biệt
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]'))) {
      return {'isValid': false, 'message': 'Mật khẩu phải có ít nhất 1 ký tự đặc biệt (!@#\$%...)'};
    }

    return {'isValid': true, 'message': ''};
  }

  void _handleServerError(String type, String message) {
    switch (type.toLowerCase()) {
      case 'fail':
      case 'error':
        if (message.toLowerCase().contains('mật khẩu') && message.toLowerCase().contains('không đúng')) {
          currentPasswordError.value = message;
        } else if (message.toLowerCase().contains('không khớp')) {
          newPasswordError.value = message;
          confirmPasswordError.value = message;
        } else {
          EasyLoading.showError(message.isNotEmpty ? message : 'Đổi mật khẩu thất bại');
        }
        break;

      case 'invalid_password':
        currentPasswordError.value = message.isNotEmpty ? message : 'Mật khẩu hiện tại không đúng';
        break;

      case 'weak_password':
        newPasswordError.value = message.isNotEmpty ? message : 'Mật khẩu mới không đủ mạnh';
        break;

      default:
        EasyLoading.showError(
          message.isNotEmpty ? message : 'Đổi mật khẩu thất bại',
        );
    }
  }

  void _handleDioException(DioException e) {
    final response = e.response?.data;
    final statusCode = e.response?.statusCode;

    // Case 1: Có response từ server
    if (response is Map<String, dynamic>) {
      final errorType = response['type']?.toString() ?? '';
      final errorMsg = response['message']?.toString() ?? '';

      // Các lỗi đặc biệt về mật khẩu
      if (errorType.toLowerCase().contains('password') || errorMsg.toLowerCase().contains('mật khẩu')) {
        if (errorMsg.toLowerCase().contains('không đúng') || errorMsg.toLowerCase().contains('sai')) {
          currentPasswordError.value = errorMsg.isNotEmpty ? errorMsg : 'Mật khẩu hiện tại không đúng';
        } else if (errorMsg.toLowerCase().contains('không khớp')) {
          newPasswordError.value = errorMsg;
          confirmPasswordError.value = errorMsg;
        } else {
          EasyLoading.showError(errorMsg.isNotEmpty ? errorMsg : 'Đổi mật khẩu thất bại');
        }
        return;
      }

      // Lỗi theo status code
      switch (statusCode) {
        case 400:
          EasyLoading.showError(errorMsg.isNotEmpty ? errorMsg : 'Dữ liệu không hợp lệ');
          break;
        case 401:
          currentPasswordError.value = 'Mật khẩu hiện tại không đúng';
          break;
        case 403:
          EasyLoading.showError('Bạn không có quyền thực hiện thao tác này');
          break;
        case 404:
          EasyLoading.showError('Không tìm thấy tài khoản');
          break;
        case 422:
          EasyLoading.showError(errorMsg.isNotEmpty ? errorMsg : 'Dữ liệu không hợp lệ');
          break;
        case 500:
          EasyLoading.showError('Lỗi máy chủ\nVui lòng thử lại sau');
          break;
        default:
          EasyLoading.showError(errorMsg.isNotEmpty ? errorMsg : 'Đã có lỗi xảy ra');
      }
    }
    // Case 2: Lỗi mạng/kết nối
    else {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          EasyLoading.showError(
            'Kết nối quá thời gian chờ\nVui lòng thử lại',
            duration: const Duration(seconds: 3),
          );
          break;

        case DioExceptionType.connectionError:
          EasyLoading.showError(
            'Không thể kết nối đến máy chủ\nKiểm tra kết nối mạng',
            duration: const Duration(seconds: 3),
          );
          break;

        case DioExceptionType.badResponse:
          EasyLoading.showError('Phản hồi từ máy chủ không hợp lệ');
          break;

        case DioExceptionType.cancel:
          EasyLoading.showToast(
            'Yêu cầu đã bị hủy',
            toastPosition: EasyLoadingToastPosition.center,
          );
          break;

        default:
          EasyLoading.showError('Đã có lỗi xảy ra\nVui lòng thử lại');
      }
    }
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
