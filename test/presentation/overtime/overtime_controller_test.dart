import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/overtime/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

// ==================== FAKES ====================

class FakeTimeKeepingRepo extends Fake implements TimeKeepingRepo {
  bool getOvertimeDetailCalled = false;
  bool getOverTimeCalled = false;
  bool createOTCalled = false;
  
  @override
  Future<ApprovalRequest> getOvertimeDetail(dynamic id) async {
    getOvertimeDetailCalled = true;
    return ApprovalRequest(id: 1, title: 'OT Test', state: 'confirm');
  }

  @override
  Future<ListData<OverTime>> getOverTime(DateTime? dateFrom, DateTime? dateTo, OTStatus status, {int page = 1, int size = 20}) async {
    getOverTimeCalled = true;
    return ListData<OverTime>(
      result: [
        OverTime(id: 1, title: 'OT 1', state: 'confirm'),
      ],
      next: null,
    );
  }

  @override
  Future<ResponseData<dynamic>> createOT(
    DateTime otDate,
    double startTime,
    double endTime,
    String reason,
    String title,
    User userLevelOne,
    User userLevelTwo,
    String typeOT,
  ) async {
    createOTCalled = true;
    return ResponseData('ok');
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  int get userId => 1;
  @override
  String get userLogin => '{"id":1, "name":"Test User", "employee_id": 1, "uid": 1}';
}

// ==================== TEST SUITE ====================

void main() {
  late OvertimeController controller;
  late FakeTimeKeepingRepo fakeRepo;
  late FakeUserRepository fakeUserRepo;

  setUpAll(() async {
    Get.testMode = true;
    await initializeDateFormatting('en', null);
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeRepo = FakeTimeKeepingRepo();
    fakeUserRepo = FakeUserRepository();

    if (Injection.locator.isRegistered<TimeKeepingRepo>()) {
      Injection.locator.unregister<TimeKeepingRepo>();
    }
    Injection.locator.registerSingleton<TimeKeepingRepo>(fakeRepo);

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(OvertimeController());
  });

  tearDown(() {
    Get.reset();
  });

  group('OvertimeController - Logic', () {
    test('getOvertimeDetail updates otDetail correctly', () async {
      await controller.getOvertimeDetail(1);
      expect(fakeRepo.getOvertimeDetailCalled, isTrue);
      expect(controller.otDetail?.id, 1);
    });

    test('getListOT updates listOT', () async {
      await controller.getListOT(true, isRefresh: true);
      expect(fakeRepo.getOverTimeCalled, isTrue);
      expect(controller.listOT.length, 1);
    });

    test('setFullName updates textFullNameController', () {
      controller.setFullName();
      expect(controller.textFullNameController.text, 'Test User');
    });

    test('canApprove logic works correctly', () {
      final list = [
        RequestApprovalUser(state: 'pending'),
        RequestApprovalUser(state: 'confirm'),
      ];
      
      expect(controller.canApprove(0, list), isTrue); // First always true
      expect(controller.canApprove(1, list), isTrue); // First is pending (key for confirm in manager status?)
      
      final list2 = [
        RequestApprovalUser(state: 'refused'),
        RequestApprovalUser(state: 'confirm'),
      ];
      expect(controller.canApprove(1, list2), isFalse);
    });
  });
}
