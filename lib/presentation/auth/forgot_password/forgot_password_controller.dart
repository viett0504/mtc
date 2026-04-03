// forgot_password_controller.dart
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/user/forgot_password_response.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  // 1. Khai báo Form State và Text/Focus Controllers
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
//   final TextEditingController cccdController = TextEditingController();
  final FocusNode focusNodeCCCD = FocusNode();

  final UserRepository _userRepo = Injection.locator<UserRepository>();
  // 2. Khai báo các biến trạng thái quan sát được (Observables)
  final RxBool isLoading = false.obs;
  final RxBool isButtonActive = false.obs; // Trạng thái kích hoạt nút

  @override
  void onInit() {
    super.onInit();
    // 3. Lắng nghe sự thay đổi của cả hai Controllers để cập nhật trạng thái nút
    usernameController.addListener(_updateButtonState);
    // cccdController.addListener(_updateButtonState);
  }

  // Cập nhật trạng thái nút (được gọi mỗi khi text thay đổi)
  void _updateButtonState() {
    final isActive = usernameController.text.trim().isNotEmpty; // && cccdController.text.trim().isNotEmpty;

    if (isButtonActive.value != isActive) {
      isButtonActive.value = isActive;
    }
  }

  Future<void> handleConfirm() async {
    FocusScope.of(Get.context!).unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    final login = usernameController.text.trim();
    try {
      final ForgotPasswordResponse response = await _userRepo.requestForgotPassword(
        login: login,
        identificationId: "identificationId",
      );
      if (response.isSuccess) {
        Get.snackbar(
          'Thành công',
          response.message ?? 'Yêu cầu tạo thành công',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
        );

        await Future.delayed(const Duration(milliseconds: 600));

        Get.toNamed(
          Routes.resetPassword,
          arguments: {
            'login': login,
            'identification_id': "identificationId",
            'validate_code': response.validateCode,
            'username': usernameController.text.trim(),
            'cccd': "identificationId",
          },
        );
        return;
      }

      switch (response.message) {
        case 'Không có thông tin người dùng với tên đăng nhập đã cung cấp':
          _showError(' Không có thông tin người dùng với tên đăng nhập đã cung cấp');
          break;

        case 'Thông tin căn cước công dân không đúng với tài khoản':
          _showError('CCCD không đúng với tài khoản.');
          break;

        case 'Thông tin không đúng hoặc bạn chưa từng đăng nhập trên thiết bị này. Hãy liên hệ quản trị viên để reset mật khẩu':
          _showError('Phát hiện đổi mật khẩu trên thiết bị lạ. Liên hệ admin để hỗ trợ.');
          break;

        default:
          _showError(response.message ?? 'Xác thực thất bại.');
      }
    } catch (e, stack) {
      debugPrint("FORGOT PASSWORD EXCEPTION: $e");
      debugPrintStack(stackTrace: stack);

      _showError('Không kết nối được máy chủ, vui lòng thử lại.');
    } finally {
      isLoading.value = false;
    }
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

  // Hàm Validator cho Tên đăng nhập
  String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Vui lòng nhập tên đăng nhập";
    }
    if (value.trim().length < 3) {
      return "Tên đăng nhập phải có ít nhất 3 ký tự";
    }
    return null;
  }

  // Hàm Validator cho Số CCCD
  String? validateCccd(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Vui lòng nhập số CCCD";
    }
    // Bạn có thể thêm kiểm tra regex/độ dài ở đây
    if (value.trim().length < 9) {
      return "Số CCCD phải có ít nhất 9 chữ số";
    }
    return null;
  }

  @override
  void onClose() {
    // 4. Giải phóng tài nguyên
    usernameController.removeListener(_updateButtonState);
    // cccdController.removeListener(_updateButtonState);
    usernameController.dispose();
    // cccdController.dispose();
    focusNodeCCCD.dispose();
    super.onClose();
  }
}
