import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/parent_organization/controllers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeUserRepository extends Fake implements UserRepository {
  bool getGraphDataCustomParentCalled = false;
  bool getJobDescriptionCalled = false;
  bool getUserInfoCalled = false;

  @override
  Future<GraphResponse?> getGraphDataCustomParent(dynamic page, dynamic offset) async {
    getGraphDataCustomParentCalled = true;
    if (page == -1) throw Exception('Error');
    return GraphResponse(
      data: GraphData(id: 1, name: 'Node 1'),
      pagination: Pagination(),
    );
  }

  @override
  Future<String?> getJobDescription(int? userId) async {
    getJobDescriptionCalled = true;
    if (userId == -1) throw Exception('Error');
    return 'Job Description';
  }

  @override
  Future<User> getUserInfo() async {
    getUserInfoCalled = true;
    return User(id: 1, name: 'Test User');
  }
}

// ==================== TEST SUITE ====================

void main() {
  late ParentOrganizationController controller;
  late FakeUserRepository fakeUserRepository;

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeUserRepository = FakeUserRepository();

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepository);

    controller = Get.put(ParentOrganizationController());
  });

  tearDown(() {
    Get.reset();
  });

  group('ParentOrganizationController - Logic', () {
    test('getGraphDataCustomParent handles success', () async {
      await controller.getGraphDataCustomParent(1, 0, 1);
      
      expect(fakeUserRepository.getGraphDataCustomParentCalled, isTrue);
      expect(controller.dataGraph, isNotNull);
      expect(controller.dataGraph?.data, isNotNull);
      expect(controller.dataGraph?.data?.id, 1);
      expect(controller.isLoading.value, isFalse);
    });

    test('getGraphDataCustomParent handles failure', () async {
      await controller.getGraphDataCustomParent(-1, 0, 1);
      
      expect(fakeUserRepository.getGraphDataCustomParentCalled, isTrue);
      expect(controller.dataGraph, isNull);
      expect(controller.isLoading.value, isFalse);
    });

    test('getJobDescriptionParent handles success', () async {
      final result = await controller.getJobDescriptionParent(1);
      
      expect(fakeUserRepository.getJobDescriptionCalled, isTrue);
      expect(result, equals('Job Description'));
    });

    test('getJobDescriptionParent handles failure', () async {
      final result = await controller.getJobDescriptionParent(-1);
      
      expect(fakeUserRepository.getJobDescriptionCalled, isTrue);
      expect(result, equals(''));
    });

    test('getUserInfo updates user correctly', () async {
      await controller.getUserInfo();
      
      expect(fakeUserRepository.getUserInfoCalled, isTrue);
      expect(controller.user.id, 1);
      expect(controller.user.name, 'Test User');
    });
  });
}
