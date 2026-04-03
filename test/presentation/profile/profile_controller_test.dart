import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/profile/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeUserRepository extends Fake implements UserRepository {
  @override
  Future<String?> getJobDescription(int? userId) async => 'Mock Job Description';

  @override
  Future<User> getUserInfo() async => User(userId: 1, name: 'Mock User');
}

class TestProfileController extends ProfileController {
  @override
  void showLoading() {}
  @override
  void dismissLoading() {}
}

void main() {
  late ProfileController controller;
  late FakeUserRepository fakeUserRepo;

  setUp(() async {
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    fakeUserRepo = FakeUserRepository();
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(TestProfileController());
  });

  tearDown(() {
    Get.delete<TestProfileController>();
  });

  group('ProfileController - Logic Tests', () {
    test('getUserInfo updates user observable', () async {
      await controller.getUserInfo();
      expect(controller.user.name, 'Mock User');
      expect(controller.user.userId, 1);
    });

    test('getJobDescription returns correct data', () async {
      final result = await controller.getJobDescription(1);
      expect(result, 'Mock Job Description');
    });

    test('setIsLoading updates internal state', () {
      controller.setIsLoading(true);
      expect(controller.isLoading, isTrue);
      controller.setIsLoading(false);
      expect(controller.isLoading, isFalse);
    });
  });
}
