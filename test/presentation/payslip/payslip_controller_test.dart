import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/presentation/payslip/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakePayslipRepository extends Fake implements PayslipRepository {
  bool getPayslipTodayCalled = false;
  
  @override
  Future<DailyWage> getPayslipToday() async {
    getPayslipTodayCalled = true;
    return const DailyWage(currentWage: 1000000);
  }
}

class FakePreferenceSource extends Fake implements PreferenceSource {
  String dailyWageCacheValue = '';
  String dailyWageCacheTimeValue = '';

  @override
  String get dailyWageCache => dailyWageCacheValue;
  
  @override
  String get dailyWageCacheTime => dailyWageCacheTimeValue;

  @override
  Future<bool> putDailyWageCache(String jsonData) async {
    dailyWageCacheValue = jsonData;
    return true;
  }

  @override
  Future<bool> putDailyWageCacheTime(String time) async {
    dailyWageCacheTimeValue = time;
    return true;
  }

  @override
  Future<void> removeDailyWageCache() async {
    dailyWageCacheValue = '';
  }

  @override
  Future<void> removeDailyWageCacheTime() async {
    dailyWageCacheTimeValue = '';
  }
}

// ==================== TEST SUITE ====================

void main() {
  late PayslipController controller;
  late FakePayslipRepository fakeRepo;
  late FakePreferenceSource fakePrefs;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeRepo = FakePayslipRepository();
    fakePrefs = FakePreferenceSource();

    if (Injection.locator.isRegistered<PayslipRepository>()) {
      Injection.locator.unregister<PayslipRepository>();
    }
    Injection.locator.registerSingleton<PayslipRepository>(fakeRepo);

    if (Injection.locator.isRegistered<PreferenceSource>()) {
      Injection.locator.unregister<PreferenceSource>();
    }
    Injection.locator.registerSingleton<PreferenceSource>(fakePrefs);

    controller = Get.put(PayslipController());
  });

  tearDown(() {
    Get.reset();
  });

  group('PayslipController - Logic', () {
    test('getCurrentWage updates currentWage and saves to cache', () async {
      await controller.getCurrentWage(forceRefresh: true);
      expect(fakeRepo.getPayslipTodayCalled, isTrue);
      expect(controller.currentWage.currentWage, 1000000);
      expect(fakePrefs.dailyWageCacheValue, contains('1000000'));
    });

    test('clearCache resets state', () async {
      await controller.getCurrentWage(forceRefresh: true);
      await controller.clearCache();
      expect(controller.currentWage.currentWage, 0);
      expect(fakePrefs.dailyWageCacheValue, isEmpty);
    });

    test('getCacheInfo returns correct strings', () async {
      await controller.clearCache();
      expect(controller.getCacheInfo(), 'Chưa có dữ liệu');
      
      await controller.getCurrentWage(forceRefresh: true);
      expect(controller.getCacheInfo(), contains('Cập nhật'));
    });
  });
}
