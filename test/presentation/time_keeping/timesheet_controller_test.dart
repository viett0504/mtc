import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_response.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/time_keeping/controllers/timesheet_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeTimeKeepingRepo extends Fake implements TimeKeepingRepo {
  int getTimeWorkCalled = 0;
  AttendanceResponse? mockResponse;

  @override
  Future<AttendanceResponse> getTimeWork(String startDate, String endDate) async {
    getTimeWorkCalled++;
    if (mockResponse != null) return mockResponse!;
    return AttendanceResponse(result: {});
  }

  @override
  Future<List<TimeKeeping>> getTimeKeeping(DateTime from, DateTime to) async {
    return [];
  }
}

// Lớp kế thừa để loại bỏ phụ thuộc EasyLoading trong Unit Test
class TestTimeKeepingController extends TimeKeepingController {
  @override
  void showLoading() {
    // Không làm gì cả trong môi trường Unit Test
  }

  @override
  void dismissLoading() {
    // Không làm gì cả trong môi trường Unit Test
  }
}

// ==================== TEST SUITE ====================

void main() {
  late TimeKeepingController controller;
  late FakeTimeKeepingRepo fakeRepo;

  setUp(() async {
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    fakeRepo = FakeTimeKeepingRepo();
    Injection.locator.registerSingleton<TimeKeepingRepo>(fakeRepo);

    // Sử dụng TestTimeKeepingController thay vì TimeKeepingController thực tế
    controller = Get.put(TestTimeKeepingController());
  });

  tearDown(() {
    Get.delete<TestTimeKeepingController>();
  });

  group('TimeKeepingController - Basic Logic', () {
    test('initial state values', () {
      expect(controller.tabIndex, 0);
      expect(controller.isLoading.value, isTrue);
      expect(controller.attendanceResponse.value, isNull);
    });

    test('setTabIndex updates value', () {
      controller.setTabIndex(1);
      expect(controller.tabIndex, 1);
    });
  });

  group('TimeKeepingController - Cache Logic', () {
    test('getTimeV2 should fetch data and cache it', () async {
      final month = DateTime(2024, 3, 1);
      
      await controller.getTimeV2(month);

      expect(fakeRepo.getTimeWorkCalled, 1);
      expect(controller.attendanceResponse.value, isNotNull);
      expect(controller.isLoading.value, isFalse);
    });

    test('getTimeV2 should use cache on second call for same month', () async {
      final month = DateTime(2024, 3, 1);
      
      await controller.getTimeV2(month);
      expect(fakeRepo.getTimeWorkCalled, 1);

      await controller.getTimeV2(month);
      expect(fakeRepo.getTimeWorkCalled, 1); // Dùng cache
    });

    test('forceRefresh should ignore cache', () async {
      final month = DateTime(2024, 3, 1);
      
      await controller.getTimeV2(month);
      expect(fakeRepo.getTimeWorkCalled, 1);

      await controller.getTimeV2(month, forceRefresh: true);
      expect(fakeRepo.getTimeWorkCalled, 2); // Bỏ qua cache
    });

    test('clearCache functions should invalidate cache', () async {
      final month = DateTime(2024, 3, 1);
      
      await controller.getTimeV2(month);
      expect(fakeRepo.getTimeWorkCalled, 1);

      controller.clearCacheForMonth(month);
      await controller.getTimeV2(month);
      expect(fakeRepo.getTimeWorkCalled, 2);

      controller.clearCache();
      await controller.getTimeV2(month);
      expect(fakeRepo.getTimeWorkCalled, 3);
    });
  });

  group('TimeKeepingController - Advanced Logic', () {
    test('refreshCurrentMonth should clear cache and refetch', () async {
      final currentMonth = controller.focusDate;
      
      await controller.getTimeV2(currentMonth);
      expect(fakeRepo.getTimeWorkCalled, 1);

      await controller.refreshCurrentMonth();
      expect(fakeRepo.getTimeWorkCalled, 2);
    });
  });
}
