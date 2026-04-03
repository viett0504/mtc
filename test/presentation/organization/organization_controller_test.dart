import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/organization/controllers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeUserRepository extends Fake implements UserRepository {
  bool getGraphDataCustomCalled = false;
  bool getJobDescriptionCalled = false;
  bool getUserInfoCalled = false;

  @override
  Future<GraphResponse?> getGraphDataCustom(dynamic page, dynamic offset, dynamic employeeId) async {
    getGraphDataCustomCalled = true;
    return GraphResponse(
      data: GraphData(id: 1, name: 'Root', childs: [GraphData(id: 2, name: 'Child')]),
      pagination: Pagination(),
    );
  }

  @override
  Future<String?> getJobDescription(int? userId) async {
    getJobDescriptionCalled = true;
    return 'Job Details';
  }

  @override
  Future<User> getUserInfo() async {
    getUserInfoCalled = true;
    return User(id: 1, name: 'Test User');
  }
}

// ==================== TEST SUITE ====================

void main() {
  late OrganizationController controller;
  late FakeUserRepository fakeUserRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeUserRepo = FakeUserRepository();

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(OrganizationController());
  });

  tearDown(() {
    Get.reset();
  });

  group('OrganizationController - Logic', () {
    test('getGraphDataCustom updates dataGraph and listData', () async {
      await controller.getGraphDataCustom(1, 0, 1);
      expect(fakeUserRepo.getGraphDataCustomCalled, isTrue);
      expect(controller.dataGraph, isNotNull);
      expect(controller.dataGraph?.data?.childs.length, 1);
    });

    test('getJobDescription returns data', () async {
      final result = await controller.getJobDescription(1);
      expect(fakeUserRepo.getJobDescriptionCalled, isTrue);
      expect(result, 'Job Details');
    });

    test('getUserInfo updates user', () async {
      await controller.getUserInfo();
      expect(fakeUserRepo.getUserInfoCalled, isTrue);
      expect(controller.user.name, 'Test User');
    });
  });
}
