import 'dart:convert';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/approve/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeUserRepository extends Fake implements UserRepository {
  String _userLoginJson = '';

  @override
  String get userLogin => _userLoginJson;

  void setUserLogin(UserLogin user) {
    _userLoginJson = json.encode(user.toJson());
  }
}

// ==================== TEST SUITE ====================

void main() {
  late FakeUserRepository fakeUserRepository;

  setUpAll(() {
    Get.testMode = true;
  });

  setUp(() {
    fakeUserRepository = FakeUserRepository();
    
    // Setup GetIt
    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepository);

    // Default user login
    fakeUserRepository.setUserLogin(UserLogin(
      employeeId: 1,
      partnerId: 1,
      applyAllocationShift: 'True',
    ));
  });

  tearDown(() {
    Get.reset();
  });

  Widget createWidgetUnderTest() {
    return GetMaterialApp(
      initialRoute: Routes.approvePage,
      getPages: [
        GetPage(name: Routes.approvePage, page: () => const ApprovePage()),
        GetPage(name: Routes.requestInOutPage, page: () => const Scaffold(body: Text('InOut Page'))),
        GetPage(name: Routes.leaveRequest, page: () => const Scaffold(body: Text('Leave Page'))),
        GetPage(name: Routes.overtime, page: () => const Scaffold(body: Text('Overtime Page'))),
        GetPage(name: Routes.business, page: () => const Scaffold(body: Text('Business Page'))),
      ],
    );
  }

  group('ApprovePage Widget Tests', () {
    testWidgets('Should display all approval items', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Phê duyệt'), findsOneWidget);
      expect(find.text('Sửa giờ vào/ra'), findsOneWidget);
      expect(find.text('Đăng ký nghỉ'), findsOneWidget);
      expect(find.text('Quản lý OT'), findsOneWidget);
      expect(find.text('Đăng ký công tác - Đào Tạo'), findsOneWidget);
      expect(find.text('Đăng ký làm việc tại nhà'), findsOneWidget);
    });

    testWidgets('Should navigate to InOut Page when "Sửa giờ vào/ra" is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sửa giờ vào/ra'));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.requestInOutPage);
    });

    testWidgets('Should navigate to Leave Page when "Đăng ký nghỉ" is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đăng ký nghỉ'));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.leaveRequest);
    });

    testWidgets('Should navigate to Overtime Page when "Quản lý OT" is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quản lý OT'));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.overtime);
    });

    testWidgets('Should navigate to Business Page with workFromHome false when "Đăng ký công tác - Đào Tạo" is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đăng ký công tác - Đào Tạo'));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.business);
      expect(Get.arguments, {'isMyRequest': false, 'isWorkFromHome': false});
    });

    testWidgets('Should navigate to Business Page with workFromHome true when "Đăng ký làm việc tại nhà" is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đăng ký làm việc tại nhà'));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, Routes.business);
      expect(Get.arguments, {'isMyRequest': false, 'isWorkFromHome': true});
    });
  });
}
