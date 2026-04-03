import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/approver/approver_model.dart' hide HolidayStatusId;
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/leave_balance/leave_balance_model.dart';
import 'package:base_getx/core/models/leave_type/leave_type.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

// ==================== FAKES ====================

class FakeLeaveRequestRepo extends Fake implements LeaveRequestRepo {
  bool getLeaveBalanceCalled = false;
  bool getLeaveTypeCalled = false;
  bool getLeaveDetailCalled = false;
  bool createLeaveRequestCalled = false;
  bool approveLeaveCalled = false;
  
  @override
  Future<LeaveBalanceModel> getLeaveBalance() async {
    getLeaveBalanceCalled = true;
    return LeaveBalanceModel(
      jsonrpc: '2.0',
      id: 1,
      result: Result(
        status: 'ok',
        employeeId: 1,
        leaveBalance: LeaveBalance(
          sumAllocation: 12.0,
          sumLeave: 2.0,
          currentExist: 10.0,
          sumAllocationLastYear: 0,
          sumPriorCompensationLastYear: 0,
          totalCompensationDays: 0,
          usedCompensationDays: 0,
          remainingCompensationDays: 0,
        ),
      ),
    );
  }

  @override
  Future<ListData<LeaveType>> getLeaveType(String dateTime) async {
    getLeaveTypeCalled = true;
    return ListData<LeaveType>(
      result: [
        LeaveType(id: 1, name: 'Annual Leave'),
      ],
      next: null,
    );
  }

  @override
  Future<LeaveDetail> getLeaveDetail(dynamic id) async {
    getLeaveDetailCalled = true;
    return LeaveDetail(
      id: 1,
      state: 'confirm',
      holidayStatusId: HolidayStatusId(id: 1, name: 'Annual Leave'),
    );
  }

  @override
  Future<ResponseData<dynamic>> createLeaveRequest(
    int typeID,
    DateTime dateFrom,
    DateTime dateTo,
    String reason,
    List<List<dynamic>> listApproverIds,
  ) async {
    createLeaveRequestCalled = true;
    return ResponseData('ok');
  }

  @override
  Future<ResponseData<dynamic>> approveLeave(int id) async {
    approveLeaveCalled = true;
    return ResponseData('ok');
  }

  @override
  Future<ListData<Leave>> getLeaveList(
    DateTime? startDate,
    DateTime? endDate,
    LeaveState status, {
    int page = 1,
    int size = 20,
  }) async {
    return ListData<Leave>(
      result: [
        Leave(id: 1, state: 'confirm'),
      ],
      next: null,
    );
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  int get userId => 1;
}

// ==================== TEST SUITE ====================

void main() {
  late LeaveRequestController controller;
  late FakeLeaveRequestRepo fakeRepo;
  late FakeUserRepository fakeUserRepo;

  setUpAll(() async {
    Get.testMode = true;
    await initializeDateFormatting('en', null);
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeRepo = FakeLeaveRequestRepo();
    fakeUserRepo = FakeUserRepository();

    if (Injection.locator.isRegistered<LeaveRequestRepo>()) {
      Injection.locator.unregister<LeaveRequestRepo>();
    }
    Injection.locator.registerSingleton<LeaveRequestRepo>(fakeRepo);

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(LeaveRequestController());
  });

  tearDown(() {
    Get.reset();
  });

  group('LeaveRequestController - Logic', () {
    test('getLeaveBalance updates lb correctly', () async {
      await controller.getLeaveBalance();
      expect(fakeRepo.getLeaveBalanceCalled, isTrue);
      expect(controller.lb.value.sumAllocation, 12);
    });

    test('getLeaveType updates typeList', () async {
      controller.setStartDate(DateTime.now());
      await controller.getLeaveType();
      expect(fakeRepo.getLeaveTypeCalled, isTrue);
      expect(controller.typeList.length, 1);
    });

    test('calculateTime handles minutes and days', () {
      final start = DateTime(2024, 1, 1, 8, 0);
      final endMin = DateTime(2024, 1, 1, 8, 30);
      final endDay = DateTime(2024, 1, 3, 8, 0);
      
      expect(controller.calculateTime(start, endMin), '30 phút');
      expect(controller.calculateTime(start, endDay), '2 ngày');
    });

    test('updateButtonState sets isEnabled correctly', () {
      controller.reasonController.text = '';
      controller.updateButtonState();
      expect(controller.isEnabled.value, isFalse);

      controller.setTypeList(LeaveType(id: 1));
      controller.setStartDate(DateTime.now());
      controller.setEndDate(DateTime.now().add(Duration(hours: 1)));
      controller.reasonController.text = 'Personal reason';
      controller.selectedApprovers.assignAll([UserId(id: 1, name: 'Approver 1')]);
      
      controller.updateButtonState();
      expect(controller.isEnabled.value, isTrue);
    });

    test('getLeaveList updates list', () async {
      await controller.getLeaveList(true, isRefresh: true);
      expect(controller.leaveDate.length, 1);
    });
  });
}
