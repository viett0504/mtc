import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/attendance_history/attendance_history_model.dart';
import 'package:base_getx/core/repository/attendance_history_repo.dart';
import 'package:base_getx/presentation/attendance_history/attendance_history_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

// ==================== FAKES ====================

class FakeAttendanceHistoryRepo extends Fake implements AttendanceHistoryRepo {
  List<Result> mockResults = [];
  bool fetchCalled = false;
  int lastFetchedPage = -1;

  @override
  Future<AttendanceHistory?> attendanceHistory({
    int page = 1,
    int size = 20,
    int employeeId = 62837,
  }) async {
    fetchCalled = true;
    lastFetchedPage = page;
    return AttendanceHistory(
      count: mockResults.length,
      prev: null,
      current: page,
      next: page + 1,
      totalPages: 5,
      totalRecord: 100,
      result: mockResults,
    );
  }
}

// ==================== TEST SUITE ====================

void main() {
  late AttendanceHistoryController controller;
  late FakeAttendanceHistoryRepo fakeRepo;

  setUpAll(() async {
    Get.testMode = true;
    await initializeDateFormatting('en', null);
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;
    fakeRepo = FakeAttendanceHistoryRepo();

    if (Injection.locator.isRegistered<AttendanceHistoryRepo>()) {
      Injection.locator.unregister<AttendanceHistoryRepo>();
    }
    Injection.locator.registerSingleton<AttendanceHistoryRepo>(fakeRepo);
  });

  tearDown(() {
    Get.reset();
  });

  group('AttendanceHistoryController Tests', () {
    test('fetchInitialData should populate records and reset pagination', () async {
      fakeRepo.mockResults = List.generate(
        10,
        (i) => Result(
          id: i,
          timestamp: DateTime(2024, 1, 1, 8 + i),
          userId: 'User $i',
          deviceId: 'Device $i',
          locationId: 'Location $i',
        ),
      );

      controller = Get.put(AttendanceHistoryController());
      await Future.delayed(Duration.zero); // Wait for onInit

      expect(controller.isFetching.value, isFalse);
      expect(controller.records.length, 10);
      expect(controller.currentPage, 1);
      expect(controller.hasMore, isFalse); // Less than 20 items
      expect(fakeRepo.fetchCalled, isTrue);
      expect(fakeRepo.lastFetchedPage, 1);
    });

    test('onLoadMore should append records', () async {
      fakeRepo.mockResults = List.generate(
        20,
        (i) => Result(id: i, timestamp: DateTime(2024, 1, 1), userId: 'U', deviceId: 'D', locationId: 'L'),
      );

      controller = Get.put(AttendanceHistoryController());
      await Future.delayed(Duration.zero);

      expect(controller.records.length, 20);
      expect(controller.hasMore, isTrue);

      // Setup next page results
      fakeRepo.mockResults = [
        Result(id: 20, timestamp: DateTime(2024, 1, 1), userId: 'U20', deviceId: 'D', locationId: 'L')
      ];

      await controller.onLoadMore();

      expect(controller.records.length, 21);
      expect(controller.currentPage, 2);
      expect(controller.hasMore, isFalse); // New batch < 20
    });

    test('onRefresh should reset list and fetch page 1', () async {
      fakeRepo.mockResults = List.generate(
        20,
        (i) => Result(id: i, timestamp: DateTime(2024, 1, 1), userId: 'U', deviceId: 'D', locationId: 'L'),
      );

      controller = Get.put(AttendanceHistoryController());
      await Future.delayed(Duration.zero);
      expect(controller.records.length, 20);

      // Update mock for refresh
      fakeRepo.mockResults = [
        Result(id: 99, timestamp: DateTime(2024, 1, 1), userId: 'New', deviceId: 'D', locationId: 'L')
      ];

      await controller.onRefresh();

      expect(controller.records.length, 1);
      expect(controller.records[0].id, 99);
      expect(controller.currentPage, 1);
    });

    test('groupbyDate should group records correctly', () {
      controller = AttendanceHistoryController(); // Manual instantiation to avoid onInit fetch for this pure logic test
      
      final r1 = Result(id: 1, timestamp: DateTime(2024, 1, 1, 8), userId: 'U', deviceId: 'D', locationId: 'L');
      final r2 = Result(id: 2, timestamp: DateTime(2024, 1, 1, 17), userId: 'U', deviceId: 'D', locationId: 'L');
      final r3 = Result(id: 3, timestamp: DateTime(2024, 1, 2, 9), userId: 'U', deviceId: 'D', locationId: 'L');

      final grouped = controller.groupbyDate([r1, r2, r3]);

      expect(grouped.keys.length, 2);
      expect(grouped['01/01/2024']?.length, 2);
      expect(grouped['02/01/2024']?.length, 1);
      expect(grouped['01/01/2024']?[0].id, 1);
      expect(grouped['01/01/2024']?[1].id, 2);
    });
  });
}
