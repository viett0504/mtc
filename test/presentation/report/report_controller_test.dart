import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/report/management_report_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/presentation/report/an_taxi/management_report_controller.dart';
import 'package:base_getx/presentation/report/tap_doan/group_overview_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeApiService extends Fake implements ApiService {
  List<dynamic> mockRawData = [];
  String? lastFromDate;
  String? lastToDate;
  String? lastTypeReport;

  @override
  Future<dynamic> getAntaxiMobileReport(String? fromDate, String? toDate, String typeReport) async {
    lastFromDate = fromDate;
    lastToDate = toDate;
    lastTypeReport = typeReport;
    return mockRawData;
  }
}

void main() {
  late ManagementReportController managementController;
  late GroupOverviewController overviewController;
  late FakeApiService fakeApiService;

  setUp(() {
    Get.testMode = true;
    fakeApiService = FakeApiService();
    
    // Register mock API service
    if (Injection.locator.isRegistered<ApiService>()) {
      Injection.locator.unregister<ApiService>();
    }
    Injection.locator.registerSingleton<ApiService>(fakeApiService);

    managementController = ManagementReportController();
    overviewController = GroupOverviewController();
  });

  tearDown(() {
    Get.reset();
    Injection.locator.reset();
  });

  group('ManagementReportController Tests', () {
    test('fetchReportData with TypeReport.day should update reportData', () async {
      managementController.typeReport.value = TypeReport.day;
      managementController.startDate.value = DateTime(2023, 10, 1);
      managementController.endDate.value = DateTime(2023, 10, 10);

      fakeApiService.mockRawData = [
        {
          'id': 303,
          'name': 'Doanh thu',
          'now_value': 1000.0,
          'last_value': 900.0,
          'diff': 100.0,
          'children': []
        },
        {
          'id': 304,
          'name': 'Chi phí',
          'now_value': 500.0,
          'last_value': 450.0,
          'diff': 50.0,
          'children': []
        },
        {
          'id': 305,
          'name': 'Lợi nhuận',
          'now_value': 500.0,
          'last_value': 450.0,
          'diff': 50.0,
          'children': []
        },
        {
          'id': 1,
          'name': 'Item 1',
          'now_value': 100.0,
          'last_value': 90.0,
          'diff': 10.0,
          'children': []
        }
      ];

      await managementController.fetchReportData();

      expect(managementController.reportData.value, isNotNull);
      expect(managementController.reportData.value!.length, 4);
      expect(managementController.totalRevenue, contains('1.000'));
      expect(managementController.totalExpenses, contains('500'));
      expect(managementController.totalProfitBeforeTax, contains('500'));
      expect(managementController.detailItems.length, 1);
      expect(managementController.detailItems.first.id, 1);
    });

    test('fetchReportData with TypeReport.month should calculate dates and fetch data', () async {
      managementController.typeReport.value = TypeReport.month;
      managementController.monthSelected.value = DateTime(2023, 10);

      fakeApiService.mockRawData = [];

      await managementController.fetchReportData();

      expect(fakeApiService.lastFromDate, '2023-10-01');
      expect(fakeApiService.lastToDate, '2023-10-31');
      expect(fakeApiService.lastTypeReport, 'month');
    });

    test('updateDateRange should update dates and fetch data', () async {
      final start = DateTime(2023, 10, 1);
      final end = DateTime(2023, 10, 5);

      fakeApiService.mockRawData = [];

      managementController.updateDateRange(start, end);

      expect(managementController.startDate.value, start);
      expect(managementController.endDate.value, end);
      expect(fakeApiService.lastFromDate, '2023-10-01');
    });
  });

  group('GroupOverviewController Tests', () {
    test('onDateChange should update selectedDate', () {
      final newDate = DateTime(2023, 11, 1);
      overviewController.onDateChange(newDate);
      expect(overviewController.selectedDate.value, newDate);
    });

    test('toggleView should cycle through indices', () {
      expect(overviewController.currentViewIndex.value, 0);
      overviewController.toggleView();
      expect(overviewController.currentViewIndex.value, 1);
      overviewController.toggleView();
      expect(overviewController.currentViewIndex.value, 2);
      overviewController.toggleView();
      expect(overviewController.currentViewIndex.value, 0);
    });
  });
}
