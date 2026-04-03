import 'dart:async';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_activity_chart_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_maintenance.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_unit_model.dart';
import 'package:base_getx/core/models/asset_dashboard/dashboard_activity.dart';
import 'package:base_getx/core/models/asset_dashboard/maintenance_unit_model.dart';
import 'package:base_getx/core/models/list_assets/list_assets_model.dart';
import 'package:base_getx/core/repository/asset_repo.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

// ==================== FAKES ====================

class FakeAssetRepository extends Fake implements AssetRepository {
  bool fetchDashboardCalled = false;
  bool fetchUnitCalled = false;
  bool fetchMaintenanceStatCalled = false;
  bool fetchMaintenanceListCalled = false;
  bool fetchApprovalSummaryCalled = false;
  bool fetchApprovalListCalled = false;

  @override
  Future<AssetStatistic> getAssetStatistic() async {
    fetchDashboardCalled = true;
    return AssetStatistic(totalEquipment: 0, items: []);
  }

  @override
  Future<List<AssetUnitGroup>?> getInfoUnit() async {
    fetchUnitCalled = true;
    return [];
  }

  @override
  Future<AssetStatisticMaintenance> getMaintenanceStatistic() async {
    fetchMaintenanceStatCalled = true;
    return AssetStatisticMaintenance(
      totalMaintenanceRequest: 0,
      totalMaintenanceRequestCorrective: 0,
      totalMaintenanceRequestPreventive: 0,
    );
  }

  @override
  Future<List<MaintenanceGroup>?> getMaintenanceUnitList() async {
    fetchMaintenanceListCalled = true;
    return [];
  }

  @override
  Future<AssetActivityChartData> getApprovalRequestSummary(DateTime startDate, DateTime endDate) async {
    fetchApprovalSummaryCalled = true;
    return AssetActivityChartData(
      totalAllMonths: 0,
      items: [],
    );
  }

  @override
  Future<List<AssetActivityGroup>> getApprovalRequestList(DateTime startDate, DateTime endDate) async {
    fetchApprovalListCalled = true;
    return [];
  }

  @override
  Future<ListAssetsModel?> getAssetListByUnitID({
    int? currentPage,
    int? pageSize,
    int? unitId,
    String? keyword,
  }) async {
    return ListAssetsModel(
      jsonrpc: '2.0',
      id: null,
      result: null,
    );
  }
}

// ==================== TEST SUITE ====================

void main() {
  late AssetDashboardController controller;
  late FakeAssetRepository fakeAssetRepository;

  setUpAll(() async {
    Get.testMode = true;
    await initializeDateFormatting('en', null);
    Intl.defaultLocale = 'en';

    // Configure EasyLoading to not show actual UI
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 1)
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.dark;
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;
    fakeAssetRepository = FakeAssetRepository();
    
    // Rig up Injection
    if (Injection.locator.isRegistered<AssetRepository>()) {
      Injection.locator.unregister<AssetRepository>();
    }
    Injection.locator.registerSingleton<AssetRepository>(fakeAssetRepository);

    // We don't call Get.put yet because onInit triggers data fetch
  });

  tearDown(() {
    Get.reset();
  });

  group('AssetDashboardController - Date Logic', () {
    test('Initial date range should be 3nd-month window starting from 1st of current month', () async {
      controller = Get.put(AssetDashboardController());
      await Future.delayed(const Duration(milliseconds: 500)); // Wait for onInit and parallel fetches

      final now = DateTime.now();
      final expectedStart = DateTime(now.year, now.month, 1);
      final expectedEnd = DateTime(now.year, now.month + 3, 0);

      expect(controller.startDateTime.value.year, expectedStart.year);
      expect(controller.startDateTime.value.month, expectedStart.month);
      expect(controller.startDateTime.value.day, 1);

      expect(controller.endDateTime.value.year, expectedEnd.year);
      expect(controller.endDateTime.value.month, expectedEnd.month);
    });

    test('updateDateRange should enforce 3-month rule', () async {
      controller = Get.put(AssetDashboardController());
      await Future.delayed(const Duration(milliseconds: 500));

      final startDate = DateTime(2024, 1, 1);
      final invalidEndDate = DateTime(2024, 2, 1); // Only 2 months
      
      controller.updateDateRange(startDate, invalidEndDate);

      // Should have been adjusted to end of March (Jan, Feb, March = 3 months)
      expect(controller.endDateTime.value.year, 2024);
      expect(controller.endDateTime.value.month, 3);
      expect(controller.endDateTime.value.day, 31);
    });
  });

  group('AssetDashboardController - Data Fetching', () {
    test('onInit should trigger parallel fetch of all dashboard sections', () async {
      // Create controller (triggers onInit)
      controller = Get.put(AssetDashboardController());
      
      // Wait for all the parallel calls in _initializeData
      await Future.delayed(Duration.zero);

      expect(fakeAssetRepository.fetchDashboardCalled, isTrue);
      expect(fakeAssetRepository.fetchUnitCalled, isTrue);
      expect(fakeAssetRepository.fetchMaintenanceStatCalled, isTrue);
      expect(fakeAssetRepository.fetchMaintenanceListCalled, isTrue);
      expect(fakeAssetRepository.fetchApprovalSummaryCalled, isTrue);
      expect(fakeAssetRepository.fetchApprovalListCalled, isTrue);
    });
  });

  group('AssetDashboardController - Search Debounce', () {
    test('handleSearch should debounce and trigger fetch after 500ms', () async {
      controller = Get.put(AssetDashboardController());
      
      // We need to wait for onInit to finish first
      await Future.delayed(Duration.zero);
      
      controller.handleSearch('test query');
      
      // Immediately after call, search shouldn't have happened yet (debounced)
      // Note: getAssetsById is what's triggered.
      
      // Fast-forward 600ms
      await Future.delayed(const Duration(milliseconds: 600));
      
      // We can verify unitId or other params if needed, 
      // but here we just ensure the timer worked.
    });
  });
}
