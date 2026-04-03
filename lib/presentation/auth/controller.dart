import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_service.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_status.dart';
import 'package:base_getx/core/sources/services/biometric/flutter_secure_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  static LoginController get call => Get.find();

  UserRepository get _userRepository => UserRepository.call;

  final TextEditingController controllerUsername = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();

  final Rx<BiometricStatus?> biometricStatus = Rx<BiometricStatus?>(null);
  final RxBool isLoadingBiometric = true.obs;

  //  Trạng thái ghi nhớ đăng nhập
  final RxBool rememberMe = false.obs;
  final RxBool hasRememberedAccount = false.obs;

  //  THÊM: Trạng thái khi login failed (để hiện form nhập lại password)
  final RxBool showPasswordInput = false.obs;

  @override
  void onReady() {
    super.onReady();
    checkBiometricAvailability();
    _loadRememberedAccount();
  }

  ///  Load thông tin đã ghi nhớ từ SecureStorage
  Future<void> _loadRememberedAccount() async {
    try {
      final credentials = await SecureStorageService.instance.getCredentials();

      if (credentials != null && credentials['username'] != null) {
        controllerUsername.text = credentials['username']!;
        hasRememberedAccount.value = true;
        rememberMe.value = true;
        showPasswordInput.value = false; // Ẩn password input ban đầu
      }
    } catch (e) {
      print('Load remembered account error: $e');
    }
  }

  ///  Xóa thông tin ghi nhớ và reset form
  Future<void> switchToOtherAccount() async {
    try {
      // Xóa credentials đã lưu
      await SecureStorageService.instance.deleteCredentials();

      // Reset form
      controllerUsername.clear();
      controllerPassword.clear();
      hasRememberedAccount.value = false;
      rememberMe.value = false;
      showPasswordInput.value = false;
    } catch (e) {
      print('Switch account error: $e');
    }
  }

  /// ✨ THÊM: Hiện form nhập lại mật khẩu khi quick login failed
  void showPasswordInputForRetry() {
    showPasswordInput.value = true;
    controllerPassword.clear();
  }

  Future<bool> login() async {
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    try {
      final username = controllerUsername.text.trim();
      final password = controllerPassword.text.trim();

      if (username.isEmpty || password.isEmpty) {
        EasyLoading.dismiss();
        return false;
      }

      await _userRepository.login(username, password);

      //  Lưu/Cập nhật credentials trong các trường hợp:
      // 1. User tích "Ghi nhớ" lần đầu
      // 2. User đã ghi nhớ và đang nhập lại password mới (retry)
      if (rememberMe.value || hasRememberedAccount.value) {
        await SecureStorageService.instance.saveCredentials(
          username: username,
          password: password,
        );
        // ✨ Reset trạng thái retry sau khi login thành công
        if (showPasswordInput.value) {
          showPasswordInput.value = false;
        }
      } else {
        // Xóa nếu bỏ tích
        await SecureStorageService.instance.deleteCredentials();
      }

      EasyLoading.dismiss();
      return true;
    } catch (e) {
      EasyLoading.dismiss();
      //  Nếu đã ghi nhớ và login failed → hiện form nhập password
      if (hasRememberedAccount.value) {
        showPasswordInputForRetry();
      }
      return false;
    }
  }

  /// Login nhanh với tài khoản đã ghi nhớ
  Future<bool> quickLogin() async {
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    try {
      final credentials = await SecureStorageService.instance.getCredentials();

      if (credentials == null || credentials['username'] == null || credentials['password'] == null) {
        EasyLoading.dismiss();
        return false;
      }

      final username = credentials['username']!;
      final password = credentials['password']!;

      await _userRepository.login(username, password);
      EasyLoading.dismiss();
      return true;
    } catch (e) {
      EasyLoading.dismiss();
      //  Khi quick login failed → hiện form nhập password
      showPasswordInputForRetry();
      return false;
    }
  }

  Future<void> checkBiometricAvailability() async {
    try {
      final status = await BiometricService().checkStatus();
      biometricStatus.value = status;
      isLoadingBiometric.value = false;
    } catch (e) {
      print('Biometric check error: $e');
      isLoadingBiometric.value = false;
    }
  }

  Future<void> handleBiometricLogin() async {
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    try {
      final credentials = await SecureStorageService.instance.getCredentials();

      if (credentials == null) {
        print('No credentials found');
        EasyLoading.dismiss();
        return;
      }

      final username = credentials['username']!;
      final password = credentials['password']!;

      final isAuthenticated = await BiometricService().authenticate(
        localizedReason: 'Đăng nhập bằng sinh trắc học',
        useErrorDialogs: true,
        stickyAuth: true,
        biometricOnly: true,
      );

      if (isAuthenticated) {
        await _userRepository.login(username, password);
        EasyLoading.dismiss();
        Get.offAllNamed(Routes.main);
      } else {
        EasyLoading.dismiss();
      }
    } catch (error) {
      print('Biometric login error: $error');
      EasyLoading.dismiss();
      // ✨ Nếu biometric login failed → hiện form nhập password
      showPasswordInputForRetry();
    }
  }

  @override
  void onClose() {
    // controllerUsername.dispose();
    // controllerPassword.dispose();
    super.onClose();
  }
}
