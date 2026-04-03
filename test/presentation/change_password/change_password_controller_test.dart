import 'dart:async';
import 'dart:io';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/core/sources/services/biometric/flutter_secure_storage.dart';
import 'package:base_getx/presentation/account/account_controller.dart';
import 'package:base_getx/presentation/change_password/change_password_controller.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeUserRepository extends Fake implements UserRepository {
  bool changePasswordCalled = false;
  dynamic changePasswordResult;
  Exception? changePasswordException;

  @override
  Future<dynamic> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
    String? db,
  }) async {
    changePasswordCalled = true;
    if (changePasswordException != null) throw changePasswordException!;
    return changePasswordResult;
  }
}

class MockPreferenceSource extends Fake implements PreferenceSource {}
class MockSecureStorageService extends Fake implements SecureStorageService {
  bool deleteCredentialsCalled = false;
  @override
  Future<void> deleteCredentials() async {
    deleteCredentialsCalled = true;
  }
}

class MockAccountController extends GetxController implements AccountController {
  bool logoutCalled = false;
  
  @override
  Future<void> logout() async {
    logoutCalled = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockBuildContext extends Fake implements BuildContext {}

void main() {
  late ChangePasswordController controller;
  late FakeUserRepository fakeUserRepo;
  late MockSecureStorageService mockSecureStorage;
  late MockAccountController mockAccountController;
  late MockBuildContext mockContext;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeUserRepo = FakeUserRepository();
    mockSecureStorage = MockSecureStorageService();
    mockAccountController = MockAccountController();
    mockContext = MockBuildContext();

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    if (Injection.locator.isRegistered<PreferenceSource>()) {
      Injection.locator.unregister<PreferenceSource>();
    }
    Injection.locator.registerSingleton<PreferenceSource>(MockPreferenceSource());

    controller = Get.put(ChangePasswordController());
  });

  tearDown(() {
    Get.reset();
  });

  group('ChangePasswordController - Form Validation', () {
    test('initial state should have button disabled and no errors', () {
      expect(controller.enableButton.value, isFalse);
      expect(controller.currentPasswordError.value, isNull);
      expect(controller.newPasswordError.value, isNull);
      expect(controller.confirmPasswordError.value, isNull);
    });

    test('filling all fields enables button', () {
      controller.currentPasswordController.text = 'oldpass';
      controller.newPasswordController.text = 'newpass';
      controller.confirmPasswordController.text = 'newpass';
      expect(controller.enableButton.value, isTrue);
    });

    test('emptying a field disables button', () {
      controller.currentPasswordController.text = 'oldpass';
      controller.newPasswordController.text = 'newpass';
      controller.confirmPasswordController.text = 'newpass';
      expect(controller.enableButton.value, isTrue);

      controller.currentPasswordController.text = '';
      expect(controller.enableButton.value, isFalse);
    });

    test('error state should fail validation for empty fields', () async {
      await controller.changePassword(mockContext);
      expect(controller.currentPasswordError.value, 'Vui lòng nhập mật khẩu hiện tại');
    });

    test('short password should fail validation', () async {
      controller.currentPasswordController.text = 'oldpass123';
      controller.newPasswordController.text = 'short';
      controller.confirmPasswordController.text = 'short';
      
      await controller.changePassword(mockContext);
      expect(controller.newPasswordError.value, 'Mật khẩu mới phải có ít nhất 8 ký tự');
    });

    test('new password matching old password should fail', () async {
      controller.currentPasswordController.text = 'SamePassword123!';
      controller.newPasswordController.text = 'SamePassword123!';
      controller.confirmPasswordController.text = 'SamePassword123!';
      
      await controller.changePassword(mockContext);
      expect(controller.newPasswordError.value, 'Mật khẩu mới không được trùng mật khẩu cũ');
    });

    test('password mismatch should fail', () async {
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'NewPass123!';
      controller.confirmPasswordController.text = 'Different123!';
      
      await controller.changePassword(mockContext);
      expect(controller.newPasswordError.value, 'Mật khẩu không khớp');
      expect(controller.confirmPasswordError.value, 'Mật khẩu không khớp');
    });
  });

  group('ChangePasswordController - Password Strength', () {
    test('missing lowercase should fail', () async {
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'UPPERCASE123!';
      controller.confirmPasswordController.text = 'UPPERCASE123!';
      
      await controller.changePassword(mockContext);
      expect(controller.newPasswordError.value, contains('chữ thường'));
    });

    test('missing uppercase should fail', () async {
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'lowercase123!';
      controller.confirmPasswordController.text = 'lowercase123!';
      
      await controller.changePassword(mockContext);
      expect(controller.newPasswordError.value, contains('chữ hoa'));
    });

    test('missing number should fail', () async {
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'NoNumbersHere!';
      controller.confirmPasswordController.text = 'NoNumbersHere!';
      
      await controller.changePassword(mockContext);
      expect(controller.newPasswordError.value, contains('chữ số'));
    });

    test('missing special char should fail', () async {
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'NoSpecialChars123';
      controller.confirmPasswordController.text = 'NoSpecialChars123';
      
      await controller.changePassword(mockContext);
      expect(controller.newPasswordError.value, contains('ký tự đặc biệt'));
    });
  });

  group('ChangePasswordController - API Interaction', () {
    test('successful change calls logout if registered', () async {
      Get.put<AccountController>(mockAccountController);
      
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'NewPass123@Valid';
      controller.confirmPasswordController.text = 'NewPass123@Valid';
      
      fakeUserRepo.changePasswordResult = {'type': 'Success', 'message': 'OK'};
      
      await controller.changePassword(mockContext);
      
      expect(fakeUserRepo.changePasswordCalled, isTrue);
      expect(mockAccountController.logoutCalled, isTrue);
    });

    test('server error "invalid_password" sets currentPasswordError', () async {
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'NewPass123@Valid';
      controller.confirmPasswordController.text = 'NewPass123@Valid';
      
      fakeUserRepo.changePasswordResult = {'type': 'invalid_password', 'message': 'Sai mật khẩu'};
      
      await controller.changePassword(mockContext);
      
      expect(controller.currentPasswordError.value, 'Sai mật khẩu');
    });

    test('DioException 401 sets currentPasswordError', () async {
      controller.currentPasswordController.text = 'OldPass123!';
      controller.newPasswordController.text = 'NewPass123@Valid';
      controller.confirmPasswordController.text = 'NewPass123@Valid';
      
      fakeUserRepo.changePasswordException = dio.DioException(
        requestOptions: dio.RequestOptions(path: ''),
        response: dio.Response(
          requestOptions: dio.RequestOptions(path: ''),
          statusCode: 401,
          data: {'type': 'fail', 'message': 'Unauthorized'}
        ),
      );
      
      await controller.changePassword(mockContext);
      
      expect(controller.currentPasswordError.value, 'Mật khẩu hiện tại không đúng');
    });
  });
}
