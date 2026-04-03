// ignore_for_file: prefer_const_constructors, avoid_print

import 'package:base_getx/core/sources/services/biometric/biometric_auth.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_status.dart';
import 'package:base_getx/presentation/auth/controller.dart';
import 'package:base_getx/presentation/auth/view.dart';
import 'package:base_getx/presentation/auth/widget/login_form.dart';
import 'package:base_getx/presentation/auth/widget/logo_header.dart';
import 'package:base_getx/presentation/auth/widget/password_field.dart';
import 'package:base_getx/presentation/auth/widget/username_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeLoginController extends LoginController {
  bool loginCalled = false;
  bool quickLoginCalled = false;
  bool switchToOtherAccountCalled = false;
  bool checkBiometricCalled = false;
  bool handleBiometricCalled = false;

  bool loginResult = true;
  bool quickLoginResult = true;

  @override
  void onInit() {
    isLoadingBiometric.value = false;
  }

  @override
  void onReady() {
    // Không gọi super.onReady()
  }

  @override
  void onClose() {
    // Tránh dispose các controller thật nếu lỡ gọi
  }

  @override
  Future<bool> login() async {
    loginCalled = true;
    return loginResult;
  }

  @override
  Future<bool> quickLogin() async {
    quickLoginCalled = true;
    return quickLoginResult;
  }

  @override
  Future<void> switchToOtherAccount() async {
    switchToOtherAccountCalled = true;
    controllerUsername.clear();
    controllerPassword.clear();
    hasRememberedAccount.value = false;
    rememberMe.value = false;
    showPasswordInput.value = false;
  }

  @override
  Future<void> checkBiometricAvailability() async {
    checkBiometricCalled = true;
    biometricStatus.value = BiometricStatus(
      type: BiometricAuthType.fingerprint,
      isHardwareAvailable: true,
      isEnrolledInSettings: true,
      message: 'OK',
      instructionMessage: '',
    );
    isLoadingBiometric.value = false;
  }

  @override
  Future<void> handleBiometricLogin() async {
    handleBiometricCalled = true;
  }

  void setRememberedAccount(String username) {
    controllerUsername.text = username;
    hasRememberedAccount.value = true;
    rememberMe.value = true;
    showPasswordInput.value = false;
  }
}

void _setScreenSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  late FakeLoginController controller;

  setUp(() {
    Get.reset();
    controller = FakeLoginController();
    Get.put<LoginController>(controller);
  });

  tearDown(() {
    Get.reset();
  });

  group('LoginController - Logic & State', () {
    test('trạng thái ban đầu rỗng', () {
      expect(controller.controllerUsername.text, '');
      expect(controller.controllerPassword.text, '');
      expect(controller.rememberMe.value, isFalse);
      expect(controller.hasRememberedAccount.value, isFalse);
      expect(controller.showPasswordInput.value, isFalse);
    });

    test('switchToOtherAccount reset đúng các trạng thái', () async {
      controller.controllerUsername.text = 'user';
      controller.rememberMe.value = true;
      controller.hasRememberedAccount.value = true;

      await controller.switchToOtherAccount();

      expect(controller.switchToOtherAccountCalled, isTrue);
      expect(controller.controllerUsername.text, '');
      expect(controller.hasRememberedAccount.value, isFalse);
      expect(controller.rememberMe.value, isFalse);
    });

    test('showPasswordInputForRetry bật showPasswordInput', () {
      controller.showPasswordInputForRetry();
      expect(controller.showPasswordInput.value, isTrue);
    });
  });

  group('LoginPage & LoginForm - Widget Tests', () {
    testWidgets('hiển thị đầy đủ LogoHeader và LoginForm', (WidgetTester tester) async {
      _setScreenSize(tester);
      await tester.pumpWidget(GetMaterialApp(home: LoginPage()));
      await tester.pump(Duration(milliseconds: 500)); // Chờ animation fade-in ban đầu

      expect(find.byType(LogoHeader), findsOneWidget);
      expect(find.byType(LoginForm), findsOneWidget);
    });

    testWidgets('UsernameField cập nhật controller', (WidgetTester tester) async {
      _setScreenSize(tester);
      await tester.pumpWidget(GetMaterialApp(home: LoginPage()));
      await tester.pump();

      await tester.enterText(find.byType(UsernameField), 'testuser');
      expect(controller.controllerUsername.text, 'testuser');
    });

    testWidgets('PasswordField cập nhật controller', (WidgetTester tester) async {
      _setScreenSize(tester);
      await tester.pumpWidget(GetMaterialApp(home: LoginPage()));
      await tester.pump();

      // Mặc định PasswordField có thể không hiện nếu hasRememberedAccount = true
      // Nhưng ban đầu nó là false nên sẽ hiện.
      await tester.enterText(find.byType(PasswordField), 'password123');
      expect(controller.controllerPassword.text, 'password123');
    });

    testWidgets('nút Login disable khi input rỗng và enable khi có text', (WidgetTester tester) async {
      _setScreenSize(tester);
      await tester.pumpWidget(GetMaterialApp(home: LoginPage()));
      await tester.pump();

      // Check button state - LoginButtonRow chứa MainLoginButton chứa ElevatedButton
      final loginButton = find.widgetWithText(ElevatedButton, 'Đăng nhập');
      await tester.ensureVisible(loginButton);
      var widget = tester.widget<ElevatedButton>(loginButton);
      expect(widget.enabled, isFalse);

      // Nhập username & password
      await tester.enterText(find.byType(UsernameField), 'user');
      await tester.enterText(find.byType(PasswordField), 'pass');
      await tester.pump();

      widget = tester.widget<ElevatedButton>(loginButton);
      expect(widget.enabled, isTrue);
    });

    testWidgets('checkbox Ghi nhớ đăng nhập hoạt động', (WidgetTester tester) async {
      _setScreenSize(tester);
      await tester.pumpWidget(GetMaterialApp(home: LoginPage()));
      await tester.pump();

      final checkbox = find.byType(Checkbox);
      await tester.ensureVisible(checkbox);
      expect(controller.rememberMe.value, isFalse);

      await tester.tap(checkbox);
      await tester.pump();
      expect(controller.rememberMe.value, isTrue);
    });

    testWidgets('khi có tài khoản ghi nhớ, UsernameField là readOnly và PasswordField ẩn', (WidgetTester tester) async {
      _setScreenSize(tester);
      controller.setRememberedAccount('saved_user');
      
      await tester.pumpWidget(GetMaterialApp(home: LoginPage()));
      await tester.pump();

      expect(find.text('saved_user'), findsOneWidget);
      
      // UsernameField -> TextField -> readOnly
      final usernameField = tester.widget<TextField>(find.descendant(
        of: find.byType(UsernameField),
        matching: find.byType(TextField),
      ));
      expect(usernameField.readOnly, isTrue);

      // PasswordField không nên xuất hiện (nếu showPasswordInput = false)
      expect(find.byType(PasswordField), findsNothing);
      expect(find.text('Đăng nhập'), findsOneWidget); // Văn bản nút vẫn là Đăng nhập
    });

    testWidgets('nhấn "Đăng nhập với tài khoản khác?" gọi switchToOtherAccount', (WidgetTester tester) async {
      _setScreenSize(tester);
      controller.setRememberedAccount('saved_user');
      
      await tester.pumpWidget(GetMaterialApp(home: LoginPage()));
      await tester.pump();

      final switchText = find.text('Đăng nhập với tài khoản khác?');
      await tester.ensureVisible(switchText);
      expect(switchText, findsOneWidget);

      await tester.tap(switchText);
      await tester.pump();

      expect(controller.switchToOtherAccountCalled, isTrue);
      expect(controller.hasRememberedAccount.value, isFalse);
      
      // Sau khi switch, trường Password nên hiện lại
      expect(find.byType(PasswordField), findsOneWidget);
    });

    testWidgets('nhấn nút đăng nhập gọi controller.login', (WidgetTester tester) async {
      _setScreenSize(tester);
      await tester.pumpWidget(GetMaterialApp(
        home: LoginPage(),
        getPages: [GetPage(name: '/main', page: () => Container())],
      ));
      await tester.pump();

      await tester.enterText(find.byType(UsernameField), 'user');
      await tester.enterText(find.byType(PasswordField), 'pass');
      await tester.pump();

      final loginButton = find.text('Đăng nhập');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pump(); // Cần thêm pump để Get thực hiện chuyển trang
      expect(controller.loginCalled, isTrue);
    });

    testWidgets('nhấn nút đăng nhập nhanh gọi controller.quickLogin', (WidgetTester tester) async {
      _setScreenSize(tester);
      controller.setRememberedAccount('saved_user');
      
      await tester.pumpWidget(GetMaterialApp(
        home: LoginPage(),
        getPages: [GetPage(name: '/main', page: () => Container())],
      ));
      await tester.pump();

      final loginButton = find.text('Đăng nhập');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pump();
      expect(controller.quickLoginCalled, isTrue);
    });
  });
}
