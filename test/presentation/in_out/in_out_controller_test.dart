import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/repository/inout_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/in_out/in_out_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

// ==================== FAKES ====================

class FakeInoutRepo extends Fake implements InoutRepo {
  bool getInOutHistoriesCalled = false;
  bool requestEditInOutCalled = false;
  bool createInOutCalled = false;
  bool actionSendCalled = false;
  bool getInOutRequestCalled = false;

  @override
  Future<ListData<InOut>> getInOutHistories(DateTime from, DateTime to, {int page = 1, int size = 20}) async {
    getInOutHistoriesCalled = true;
    return ListData<InOut>(
      result: [
        InOut(id: 1, date: '2024-01-01', checkIn: '08:00', checkOut: '17:00'),
      ],
      next: null,
    );
  }

  @override
  Future<void> requestEditInOut(int id, DateTime dateIn, DateTime dateOut, String reason) async {
    requestEditInOutCalled = true;
  }

  @override
  Future<dynamic> createInOut(
      {required String date, required String type, String? reason, int? approveId, String? time}) async {
    createInOutCalled = true;
    return {
      'result': 123,
      'error': null,
    };
  }

  @override
  Future<dynamic> actionSend(int? id) async {
    actionSendCalled = true;
    return {};
  }

  @override
  Future<ListData<InOutRequest>> getInOutRequest(String state, {int page = 1, int size = 20}) async {
    getInOutRequestCalled = true;
    return ListData<InOutRequest>(
      result: [
        InOutRequest(id: 1, title: 'Test Request', state: 'confirm'),
      ],
      next: null,
    );
  }

  @override
  Future<void> uploadImageInOut(List<dynamic> files, int resId) async {
    // Mock upload
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  int get userId => 1;
}

// ==================== TEST SUITE ====================

void main() {
  late InOutController controller;
  late FakeInoutRepo fakeInoutRepo;
  late FakeUserRepository fakeUserRepository;

  setUpAll(() async {
    Get.testMode = true;
    await initializeDateFormatting('en', null);
  });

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

    controller = Get.put(InOutController());
  });

  tearDown(() {
    Get.reset();
  });

  group('InOutController - Logic', () {
    test('getInOutList should update listInOut correctly', () async {
      await controller.getInOutList(isRefresh: true);

      expect(fakeInoutRepo.getInOutHistoriesCalled, isTrue);
      expect(controller.listInOut.length, 1);
      expect(controller.listInOut[0].id, 1);
    });

    test('editInOut should trigger repo method', () async {
      await controller.editInOut(1, DateTime.now(), DateTime.now(), 'Wrong time');

      expect(fakeInoutRepo.requestEditInOutCalled, isTrue);
      expect(controller.indexEdit, -1);
    });

    test('getEditList should update listEdit correctly', () async {
      await controller.getEditList(isRefresh: true);

      expect(fakeInoutRepo.getInOutRequestCalled, isTrue);
      expect(controller.listEdit.length, 1);
      expect(controller.listEdit[0].id, 1);
    });

    test('createInOutEdit should fail if reason is empty', () async {
      controller.reasonController.text = '';
      await controller.createInOutEdit();

      expect(fakeInoutRepo.createInOutCalled, isFalse);
    });
  });
}
