import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/user/forgot_password_response.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/auth/forgot_password/forgot_password_controller.dart';
import 'package:base_getx/presentation/auth/forgot_password/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES & MOCKS ====================

class FakeUserRepository extends Fake implements UserRepository {
  @override
  Future<ForgotPasswordResponse> requestForgotPassword({
    required String login,
    required String identificationId,
  }) async {
    return ForgotPasswordResponse(
      status: 'success',
      message: 'Yêu cầu tạo thành công',
      validateCode: '123456',
    );
  }
}

// ==================== TEST SUITE ====================

void main() {
  setUpAll(() {
    Get.testMode = true;
  });

  late ForgotPasswordController controller;
  late FakeUserRepository fakeUserRepository;

  setUp(() {
    Get.reset();
    fakeUserRepository = FakeUserRepository();
    Injection.locator.reset();
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepository);
    
    controller = ForgotPasswordController();
    Get.put<ForgotPasswordController>(controller);
  });

  tearDown(() {
    Get.reset();
    Get.deleteAll(force: true);
    Injection.locator.reset();
  });

  group('ForgotPasswordController - Logic', () {
    test('Initial state should be correct', () {
      expect(controller.usernameController.text, '');
      expect(controller.isLoading.value, isFalse);
      expect(controller.isButtonActive.value, isFalse);
    });

    test('Validation logic for username', () {
      expect(controller.validateUsername(''), 'Vui lòng nhập tên đăng nhập');
      expect(controller.validateUsername('ab'), 'Tên đăng nhập phải có ít nhất 3 ký tự');
      expect(controller.validateUsername('user123'), isNull);
    });

    test('isButtonActive updates correctly', () {
      controller.usernameController.text = 'tester';
      expect(controller.isButtonActive.value, isTrue);
      
      controller.usernameController.text = '';
      expect(controller.isButtonActive.value, isFalse);
    });
  });
}
