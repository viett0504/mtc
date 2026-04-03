import 'dart:core';
import 'package:base_getx/core/models/asset_report/expense_report/expense_model.dart';
import 'package:base_getx/core/models/asset_report/inspect_report/inspect_model.dart';
import 'package:base_getx/core/models/asset_report/maintenance_report/maintenance_model.dart';
import 'package:base_getx/core/models/asset_report/regular_maintenance_report/regular_maintenance_model.dart';
import 'package:base_getx/core/models/asset_report/request_report/request_model.dart';
import 'package:base_getx/core/repository/asset_report_repo.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/models/asset_report/asset_report_items_model.dart';

class AssetStatisticController extends GetxController {
  final AssetReportRepository _repository = AssetReportRepository();

  final RxString maintenanceUnit = ''.obs;
  final maintenanceDateTo = Rxn<DateTime>();
  final maintenanceDateFrom = Rxn<DateTime>();

  final assetDateTo = Rxn<DateTime>();
  final assetDateFrom = Rxn<DateTime>();

  final RxString expenseUnit = ''.obs; // nếu có lọc đơn vị
  final expenseDateTo = Rxn<DateTime>();
  final expenseDateFrom = Rxn<DateTime>();

  final RxString inspectUnit = ''.obs;
  final inspectDateTo = Rxn<DateTime>();
  final inspectDateFrom = Rxn<DateTime>();

  final RxString regularLocation = ''.obs;
  final regularDateTo = Rxn<DateTime>();
  final regularDateFrom = Rxn<DateTime>();

  final RxString requestUnit = ''.obs;
  final RxString requestLocation = ''.obs;
  final requestDateTo = Rxn<DateTime>();
  final requestDateFrom = Rxn<DateTime>();

  final RxList<Map<String, dynamic>> chartDataExpense = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> chartDataRequest = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> chartDataRegular = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> chartDataInspect = <Map<String, dynamic>>[].obs;

  final allRequests = <AllRequest>[].obs;
  final filteredItems = <Map<String, dynamic>>[].obs;
  final totalAssets = 0.obs;

  final RxString selectedType = ''.obs;
  final dynamic selectedKeyword = ''.obs;
  final assetReport = Rxn<AssetReport>();

  final byLocationList = <ByLocation?>[].obs;
  final RxInt totalExpense = 0.obs;

  final reMaintenance = Rxn<RegularMaintenance>();
  final RxInt totalReMaintenance = 0.obs;
  final allResult = <Result?>[].obs;

  final inspect = Rxn<MaintenanceCheck>();
  final RxInt totalInspect = 0.obs;
  final allInspectResult = <InspectResult?>[].obs;

  final reportRequest = Rxn<ReportRequest>();
  final isLoading = false.obs;
  final allReportResult = <ResultRequest?>[].obs;
  final RxInt totalRequest = 0.obs;
  final RxList<Organizing> organizingUnits = <Organizing>[].obs;
  final RxList<Organizing> organizingLocations = <Organizing>[].obs;

  final allWork = 0.obs;
  final allScheduledWork = 0.obs;
  final allScheduledWorkDone = 0.obs;
  final allUnscheduledWorkDone = 0.obs;
  final allUnscheduledWork = 0.obs;
  final RxInt percentScheduledWork = 0.obs;
  final RxInt percentUnscheduledWork = 0.obs;
  final RxInt percentTotalWorkDone = 0.obs;
  final RxInt percentScheduledWorkDone = 0.obs;
  final RxInt percentUnscheduledWorkDone = 0.obs;

  final RxList<OrganizingUnitMaintenance> units = <OrganizingUnitMaintenance>[].obs;

  Future<void> getAllData() async {
    try {
      await Future.wait([
        getMaintenanceData(),
        getData('assets_type'),
        getDataExpense(),
        getInspectData(),
        getRegularMaintenanceData(),
        getRequestData(),
      ]);
    } catch (e) {
      return;
    }
  }

// Bao cao tai san
  List<AssetsType> getAllAssetsType() {
    return assetReport.value?.allRequests?.first.assetsType ?? [];
  }

  Future<void> getData(String keyword) async {
    selectedKeyword.value = keyword;
    final result = await _repository.fetchAssetReport(keyword);
    assetReport.value = result;
    final allRequests = result?.allRequests ?? [];
    List<Map<String, dynamic>> items = [];

    for (final request in allRequests) {
      final assets = request.assets ?? [];
      for (final asset in assets) {
        dynamic field;

        switch (keyword) {
          case 'assets_type':
          case 'location':
            field = asset.maintenanceEquipmentCategory;
            break;
          case 'assets_group':
            field = asset.maintenanceEquipmentState;
            break;
          default:
            field = null;
        }

        if (field != null) {
          String displayName;
          if (field is MaintenanceEquipmentState) {
            displayName = field.label ?? '---';
          } else if (field is MaintenanceEquipmentCategory) {
            displayName = field.name ?? '---';
          } else {
            displayName = '---';
          }
          int count = field.number ?? 0;

          items.add({
            "name": displayName,
            "count": count,
          });
        }
      }
    }
    filteredItems.value = items;
    totalAssets.value = items.fold<int>(0, (sum, item) => sum + (item['count'] as int));
  }

// Bao cao chi phi
  Future<void> getDataExpense() async {
    try {
      final result = await _repository.getExpense(
        date_to: expenseDateTo.value,
        date_from: expenseDateFrom.value,
      );
      if (result != null) {
        totalExpense.value = result.total?.toInt() ?? 0;
        byLocationList.value = result.byLocation ?? [];

        chartDataExpense.value = byLocationList
            .map(
              (e) => {
                "name": e?.name ?? '',
                "value": e?.amountTotal ?? 0,
              },
            )
            .toList();
      }
    } catch (e) {}
  }

  // Bao cao bao tri dinh ki
  Future<void> getRegularMaintenanceData() async {
    final data = await _repository.getRegularMaintenance(
      location: regularLocation.value,
      date_to: regularDateTo.value,
      date_from: regularDateFrom.value,
    );
    if (data == null) return;

    // Update Rx variables
    reMaintenance.value = data;
    totalReMaintenance.value = data.total ?? 0;
    allResult.value = data.result ?? [];

    // Convert by_maintenance_type => chartData
    chartDataRegular.value = (data.byMaintenanceType ?? [])
        .map(
          (e) => {
            "name": e.name ?? '',
            "value": e.count ?? 0,
          },
        )
        .toList();
  }

  //Bao cao kiem tra
  Future<void> getInspectData() async {
    final data = await _repository.getInspect(
      date_to: inspectDateTo.value,
      date_from: inspectDateFrom.value,
      unit: inspectUnit.value,
    );
    if (data == null) return;

    inspect.value = data;
    totalInspect.value = data.total ?? 0;
    allInspectResult.value = data.result ?? [];

    chartDataInspect.value = (data.byMaintenanceType ?? [])
        .map(
          (e) => {
            "name": e.name ?? '',
            "value": e.count ?? 0,
          },
        )
        .toList();
  }

  //Bao cao yeu cau
  Future<void> getRequestData() async {
    isLoading.value = true;

    final data = await _repository.getReportRequest(
      location: requestLocation.value,
      unit: requestUnit.value,
      date_to: requestDateTo.value,
      date_from: requestDateFrom.value,
    );

    if (data != null) {
      reportRequest.value = data;
      allReportResult.value = data.result ?? [];
      totalRequest.value = data.total ?? 0;

      organizingUnits.value = data.organizingUnits ?? [];
      organizingUnits.refresh();

      organizingLocations.value = data.organizingLocations ?? [];
      organizingLocations.refresh();

      chartDataRequest.value = (data.byMaintenanceType ?? [])
          .map(
            (e) => {
              "name": e.name ?? "---",
              "value": e.count ?? 0,
            },
          )
          .toList();
    } else {
      reportRequest.value = null;
    }

    isLoading.value = false;
  }

  //Bao cao hieu suat bao tri
  Future<void> getMaintenanceData() async {
    final data = await _repository.getReportMaintenance(
      unit: maintenanceUnit.value,
      date_to: maintenanceDateTo.value,
      date_from: maintenanceDateFrom.value,
    );

    if (data == null) return;
    allWork.value = data.requestsAll ?? 0;
    allScheduledWork.value = data.requestsAllSchedule ?? 0;
    allScheduledWorkDone.value = data.requestsSchedule ?? 0;
    allUnscheduledWorkDone.value = data.requestsNoSchedule ?? 0;
    allUnscheduledWork.value = allWork.value - allScheduledWork.value ?? 0;

    percentScheduledWork.value = allWork.value == 0 ? 0 : (allScheduledWork.value / allWork.value * 100).round();

    percentUnscheduledWork.value = allWork.value == 0 ? 0 : (allUnscheduledWork / allWork.value * 100).round();

    percentTotalWorkDone.value = allWork.value == 0
        ? 0
        : ((allScheduledWorkDone.value + allUnscheduledWorkDone.value) / allWork.value * 100).round();

    percentScheduledWorkDone.value =
        allScheduledWork.value == 0 ? 0 : ((allScheduledWorkDone.value / allScheduledWork.value) * 100).round();

    percentUnscheduledWorkDone.value =
        allUnscheduledWork == 0 ? 0 : ((allUnscheduledWorkDone.value / allUnscheduledWork.value) * 100).round();

    units.value = data.organizingUnits ?? [];
  }
}
