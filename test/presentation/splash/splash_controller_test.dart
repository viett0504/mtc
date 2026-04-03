import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/splash/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeUserRepository extends Fake implements UserRepository {
  bool _isLogin = false;
  @override
  bool get isLogin => _isLogin;
  void setLogin(bool value) => _isLogin = value;
}

void main() {
  late SplashController controller;
  late FakeUserRepository fakeUserRepo;

  setUp(() async {
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    fakeUserRepo = FakeUserRepository();
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(SplashController());
  });

  tearDown(() {
    Get.delete<SplashController>();
  });

  group('SplashController - Logic Tests', () {
    test('checkAuthState returns true when logged in', () async {
      fakeUserRepo.setLogin(true);
      final result = await controller.checkAuthState();
      expect(result, isTrue);
    });

    test('checkAuthState returns false when not logged in', () async {
      fakeUserRepo.setLogin(false);
      final result = await controller.checkAuthState();
      expect(result, isFalse);
    });
  });
}
