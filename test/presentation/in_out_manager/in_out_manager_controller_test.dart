import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/repository/inout_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/in_out_manager/in_out_manager_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeInoutRepo extends Fake implements InoutRepo {
  bool getMyInOutRequestCalled = false;
  bool getInOutManagerRequestCalled = false;
  bool refuseRequestCalled = false;
  bool cancelRequestInOutCalled = false;
  bool approveRequestCalled = false;

  @override
  Future<ListData<MyInOutRequest>> getMyInOutRequest(
    String? state,
    bool? isMyRequest, {
    int page = 1,
    int size = 20,
  }) async {
    getMyInOutRequestCalled = true;
    return ListData<MyInOutRequest>(
      result: [
        const MyInOutRequest(id: 1, title: 'My Request 1', state: 'confirm'),
      ],
      next: null,
    );
  }

  @override
  Future<ListData<MyInOutRequest>> getInOutManagerRequest(
    String state, {
    int page = 1,
    int size = 20,
  }) async {
    getInOutManagerRequestCalled = true;
    return ListData<MyInOutRequest>(
      result: [
        const MyInOutRequest(id: 2, title: 'Manager Request 1', state: 'confirm'),
      ],
      next: null,
    );
  }

  @override
  Future<void> refuseRequest(int id, String reason) async {
    refuseRequestCalled = true;
  }

  @override
  Future<void> cancelRequestInOut(int id, String reason) async {
    cancelRequestInOutCalled = true;
  }

  @override
  Future<ResponseData<dynamic>> approveRequest(int id) async {
    approveRequestCalled = true;
    return ResponseData(null);
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  int get userId => 1;
}

// ==================== TEST SUITE ====================

void main() {
  late InOutManagerController controller;
  late FakeInoutRepo fakeInoutRepo;
  late FakeUserRepository fakeUserRepository;

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeInoutRepo = FakeInoutRepo();
    fakeUserRepository = FakeUserRepository();

    if (Injection.locator.isRegistered<InoutRepo>()) {
      Injection.locator.unregister<InoutRepo>();
    }
    Injection.locator.registerSingleton<InoutRepo>(fakeInoutRepo);

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepository);

    controller = Get.put(InOutManagerController());
  });

  tearDown(() {
    Get.reset();
  });

  group('InOutManagerController - Logic', () {
    test('getMyRequests should update myRequests correctly', () async {
      controller.getMyRequests(isRefresh: true);
      // Wait for async call inside void method
      await Future.delayed(Duration.zero);
      
      expect(fakeInoutRepo.getMyInOutRequestCalled, isTrue);
      expect(controller.myRequests.length, 1);
      expect(controller.myRequests[0].id, 1);
    });

    test('getHistories should update histories correctly', () async {
      controller.getHistories(isRefresh: true);
      // Wait for async call inside void method
      await Future.delayed(Duration.zero);
      
      expect(fakeInoutRepo.getInOutManagerRequestCalled, isTrue);
      expect(controller.histories.length, 1);
      expect(controller.histories[0].id, 2);
    });

    test('refuseRequest should trigger repo method', () async {
      await controller.refuseRequest(1, 'Reason');
      expect(fakeInoutRepo.refuseRequestCalled, isTrue);
    });

    test('cancelRequestInOut should trigger repo method', () async {
      await controller.cancelRequestInOut(1, 'Reason');
      expect(fakeInoutRepo.cancelRequestInOutCalled, isTrue);
    });

    test('approveRequest should trigger repo method', () async {
      await controller.approveRequest(1);
      expect(fakeInoutRepo.approveRequestCalled, isTrue);
    });
  });
}
