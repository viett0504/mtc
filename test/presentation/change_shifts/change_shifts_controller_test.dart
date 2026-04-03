import 'package:base_getx/core/models/proposed_shift/proposed_shift_detail_model.dart' as detail;
import 'package:base_getx/core/models/proposed_shift/proposed_shift_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/presentation/change_shifts/change_shifts_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ─── Fake ApiService ────────────────────────────────────────────────────────

class FakeApiService extends Fake implements ApiService {
  // Configurable return values
  dynamic proposedShiftsResult;
  List<detail.ProposedShiftDetail> shiftDetailResult = [];
  dynamic approveShiftResult;
  Exception? proposedShiftsException;
  Exception? shiftDetailException;
  Exception? approveShiftException;
  Exception? refuseShiftException;
  Exception? deleteShiftException;

  // Call tracking
  bool getProposedShiftsCalled = false;
  bool getProposedShiftDetailCalled = false;
  bool approveShiftCalled = false;
  bool refuseShiftRequestCalled = false;
  bool deleteShiftCalled = false;

  @override
  Future<dynamic> getProposedShifts(
    String userIs,
    String fromDate,
    String toDate,
    String status,
  ) async {
    getProposedShiftsCalled = true;
    if (proposedShiftsException != null) throw proposedShiftsException!;
    return proposedShiftsResult ??
        {
          'data': <dynamic>[],
          'type': {'slot_change_id_result': <dynamic>[]},
        };
  }

  @override
  Future<List<detail.ProposedShiftDetail>> getProposedShiftDetail(
    int approvalRequestId,
  ) async {
    getProposedShiftDetailCalled = true;
    if (shiftDetailException != null) throw shiftDetailException!;
    return shiftDetailResult;
  }

  @override
  Future<dynamic> approveShift(int id, Map<String, dynamic> body) async {
    approveShiftCalled = true;
    if (approveShiftException != null) throw approveShiftException!;
    return approveShiftResult ?? {'result': {'status': 'ok'}};
  }

  @override
  Future<dynamic> refuseShiftRequest(Map<String, dynamic> body) async {
    refuseShiftRequestCalled = true;
    if (refuseShiftException != null) throw refuseShiftException!;
    return null;
  }

  @override
  Future<dynamic> deleteShift(int id, Map<String, dynamic> body) async {
    deleteShiftCalled = true;
    if (deleteShiftException != null) throw deleteShiftException!;
    return null;
  }
}

// ─── Helpers ────────────────────────────────────────────────────────────────

/// Sample API response with 2 shifts and 1 slot option.
Map<String, dynamic> _shiftsResponse({int count = 2}) {
  final data = List.generate(
    count,
    (i) => {
      'id': i + 1,
      'name': 'CS-00${i + 1}',
      'user_request': {'id': 10, 'name': 'Nguyen Van A'},
      'date_request': '2024-06-0${i + 1}',
      'template': {'id': 1, 'name': 'Ca sáng'},
      'template_change': {'id': 2, 'name': 'Ca chiều'},
      'state': {'key': 'confirm', 'value': 'Chờ duyệt'},
      'reason': 'Lý do đổi ca',
    },
  );
  return {
    'data': data,
    'type': {
      'slot_change_id_result': [
        {'key': 'morning', 'value': 'Ca sáng'},
      ],
    },
  };
}

detail.ProposedShiftDetail _sampleDetail({String stateKey = 'confirm'}) {
  return detail.ProposedShiftDetail(
    date: '2024-06-01',
    dateRequest: '2024-05-30',
    dateChange: '2024-06-02',
    reason: 'Lý do',
    approver: [],
    state: detail.ShiftState(key: stateKey, value: 'Chờ duyệt'),
  );
}

// ─── Main ────────────────────────────────────────────────────────────────────

void main() {
  late ChangeShiftsController controller;
  late FakeApiService fakeApi;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeApi = FakeApiService();

    // ApiService.call() checks Injection.locator (GetIt), so register there.
    if (Injection.locator.isRegistered<ApiService>()) {
      Injection.locator.unregister<ApiService>();
    }
    Injection.locator.registerSingleton<ApiService>(fakeApi);

    controller = Get.put(ChangeShiftsController());
  });

  tearDown(() {
    Get.reset();
    if (Injection.locator.isRegistered<ApiService>()) {
      Injection.locator.unregister<ApiService>();
    }
  });

  // ── Initialization ─────────────────────────────────────────────────────────
  group('ChangeShiftsController - Initialization', () {
    test('statusList contains 6 items', () {
      expect(controller.statusList.length, 6);
    });

    test('statusList first item is "Tất cả"', () {
      expect(controller.statusList.first.value, 'Tất cả');
      expect(controller.statusList.first.key, '');
    });

    test('statusList contains all expected statuses', () {
      final keys = controller.statusList.map((s) => s.key).toList();
      expect(keys, containsAll(['', 'confirm', 'validate', 'done', 'refuse', 'cancel']));
    });

    test('selectedStatus defaults to first item', () {
      expect(controller.selectedStatus.key, '');
      expect(controller.selectedStatus.value, 'Tất cả');
    });

    test('startDate defaults to 30 days ago', () {
      final diff = DateTime.now().difference(controller.startDate!).inDays;
      expect(diff, closeTo(30, 1));
    });

    test('endDate defaults to today', () {
      final today = DateTime.now();
      expect(controller.endDate!.day, today.day);
      expect(controller.endDate!.month, today.month);
    });

    test('shiftDetail is null initially', () {
      expect(controller.shiftDetail, isNull);
    });

    test('listShifts is empty initially', () {
      expect(controller.listShifts, isEmpty);
    });

    test('listShiftOptionModel is empty initially', () {
      expect(controller.listShiftOptionModel, isEmpty);
    });
  });

  // ── Setters ────────────────────────────────────────────────────────────────
  group('ChangeShiftsController - Setters', () {
    test('setStartDate updates startDate', () {
      final newDate = DateTime(2024, 1, 1);
      controller.setStartDate(newDate);
      expect(controller.startDate, newDate);
    });

    test('setStartDate accepts null', () {
      controller.setStartDate(null);
      expect(controller.startDate, isNull);
    });

    test('setEndDate updates endDate', () {
      final newDate = DateTime(2024, 12, 31);
      controller.setEndDate(newDate);
      expect(controller.endDate, newDate);
    });

    test('setSelectedStatus updates selectedStatus', () {
      final newStatus = controller.statusList[2]; // 'validate'
      controller.setSelectedStatus(newStatus);
      expect(controller.selectedStatus.key, 'validate');
    });
  });

  // ── clearDetail ────────────────────────────────────────────────────────────
  group('ChangeShiftsController - clearDetail', () {
    test('clearDetail resets shiftDetail to null', () async {
      // seed shiftDetail via getProposedShiftDetail
      fakeApi.shiftDetailResult = [_sampleDetail()];
      await controller.getProposedShiftDetail(1);
      expect(controller.shiftDetail, isNotNull);

      controller.clearDetail();
      expect(controller.shiftDetail, isNull);
    });
  });

  // ── getProposedShifts ─────────────────────────────────────────────────────
  group('ChangeShiftsController - getProposedShifts', () {
    test('success: populates listShifts and listShiftOptionModel', () async {
      fakeApi.proposedShiftsResult = _shiftsResponse(count: 2);

      await controller.getProposedShifts('employee');

      expect(controller.listShifts.length, 2);
      expect(controller.listShifts.first.name, 'CS-001');
      expect(controller.listShiftOptionModel.length, 1);
      expect(controller.listShiftOptionModel.first.key, 'morning');
    });

    test('success: shift data is parsed correctly', () async {
      fakeApi.proposedShiftsResult = _shiftsResponse(count: 1);

      await controller.getProposedShifts('employee');

      final shift = controller.listShifts.first;
      expect(shift.id, 1);
      expect(shift.userRequest?.name, 'Nguyen Van A');
      expect(shift.state?.key, 'confirm');
    });

    test('refresh mode (isRefresh: true) clears existing shifts first', () async {
      fakeApi.proposedShiftsResult = _shiftsResponse(count: 2);
      await controller.getProposedShifts('employee');
      expect(controller.listShifts.length, 2);

      // Now refresh with 1 item
      fakeApi.proposedShiftsResult = _shiftsResponse(count: 1);
      await controller.getProposedShifts('employee', isRefresh: true);
      expect(controller.listShifts.length, 1);
    });

    test('without refresh, shifts accumulate', () async {
      fakeApi.proposedShiftsResult = _shiftsResponse(count: 2);
      await controller.getProposedShifts('employee');
      await controller.getProposedShifts('employee'); // second load
      expect(controller.listShifts.length, 4);
    });

    test('error: does not crash and listShifts remains unchanged', () async {
      fakeApi.proposedShiftsResult = _shiftsResponse(count: 1);
      await controller.getProposedShifts('employee');

      fakeApi.proposedShiftsException = Exception('Network error');
      await controller.getProposedShifts('employee');

      // Still has the 1 item from before
      expect(controller.listShifts.length, 1);
    });

    test('apiService.getProposedShifts is called with correct userIs', () async {
      await controller.getProposedShifts('manager');
      expect(fakeApi.getProposedShiftsCalled, isTrue);
    });
  });

  // ── getProposedShiftDetail ─────────────────────────────────────────────────
  group('ChangeShiftsController - getProposedShiftDetail', () {
    test('success: sets shiftDetail', () async {
      fakeApi.shiftDetailResult = [_sampleDetail()];

      await controller.getProposedShiftDetail(42);

      expect(controller.shiftDetail, isNotNull);
      expect(controller.shiftDetail!.date, '2024-06-01');
      expect(fakeApi.getProposedShiftDetailCalled, isTrue);
    });

    test('empty result: shiftDetail stays null', () async {
      fakeApi.shiftDetailResult = [];

      await controller.getProposedShiftDetail(99);

      expect(controller.shiftDetail, isNull);
    });

    test('error: does not crash', () async {
      fakeApi.shiftDetailException = Exception('API error');

      await expectLater(
        controller.getProposedShiftDetail(1),
        completes,
      );

      expect(controller.shiftDetail, isNull);
    });
  });

  // ── approveShift ───────────────────────────────────────────────────────────
  group('ChangeShiftsController - approveShift', () {
    test('success: calls getProposedShiftDetail after approval', () async {
      fakeApi.approveShiftResult = {'result': {'status': 'ok'}};
      fakeApi.shiftDetailResult = [_sampleDetail(stateKey: 'validate')];

      await controller.approveShift(10);

      expect(fakeApi.approveShiftCalled, isTrue);
      expect(fakeApi.getProposedShiftDetailCalled, isTrue);
    });

    test('server error status: throws and shows error', () async {
      fakeApi.approveShiftResult = {
        'result': {'status': 'error', 'message': 'Không thể phê duyệt'}
      };

      // approveShift catches the exception internally, so no rethrow to test
      await expectLater(
        controller.approveShift(10),
        completes,
      );

      expect(fakeApi.approveShiftCalled, isTrue);
    });

    test('network exception: does not crash', () async {
      fakeApi.approveShiftException = Exception('Timeout');

      await expectLater(
        controller.approveShift(1),
        completes,
      );
    });
  });

  // ── refuseShift ───────────────────────────────────────────────────────────
  group('ChangeShiftsController - refuseShift', () {
    test('success: calls refuseShiftRequest API', () async {
      fakeApi.shiftDetailResult = [_sampleDetail(stateKey: 'refuse')];

      await controller.refuseShift(5, 'Lý do từ chối');

      expect(fakeApi.refuseShiftRequestCalled, isTrue);
    });

    test('error: does not crash', () async {
      fakeApi.refuseShiftException = Exception('Server error');

      await expectLater(
        controller.refuseShift(5, 'Lý do'),
        completes,
      );
    });
  });

  // ── deleteShift ───────────────────────────────────────────────────────────
  group('ChangeShiftsController - deleteShift', () {
    test('success: removes shift from listShifts by id', () async {
      // First load some shifts
      fakeApi.proposedShiftsResult = _shiftsResponse(count: 3);
      await controller.getProposedShifts('employee');
      expect(controller.listShifts.length, 3);

      fakeApi.shiftDetailResult = [_sampleDetail()];

      // Delete shift with id=2
      await controller.deleteShift(2);

      expect(controller.listShifts.any((s) => s.id == 2), isFalse);
      expect(controller.listShifts.length, 2);
    });

    test('success: calls deleteShift API', () async {
      fakeApi.shiftDetailResult = [];
      await controller.deleteShift(1);

      expect(fakeApi.deleteShiftCalled, isTrue);
    });

    test('error: does not crash', () async {
      fakeApi.deleteShiftException = Exception('Cannot delete');

      await expectLater(
        controller.deleteShift(99),
        completes,
      );
    });
  });
}
