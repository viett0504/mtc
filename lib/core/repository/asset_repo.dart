import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_activity_chart_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_maintenance.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_unit_model.dart';
import 'package:base_getx/core/models/asset_dashboard/dashboard_activity.dart';
import 'package:base_getx/core/models/asset_dashboard/maintenance_unit_model.dart';
import 'package:base_getx/core/models/list_assets/list_assets_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class AssetRepository {
  static AssetRepository get call => Injection.locator<AssetRepository>();

  Future<AssetStatistic> getAssetStatistic() async {
    final response = await ApiService.call().getAssetStatistic();
    return response.data;
  }

  Future<List<AssetUnitGroup>?> getInfoUnit() async {
    final json = await ApiService.call().getInfoUnit();
    final response = AssetUnitResponse.fromJson(json);
    return response.data != null && response.data!.isNotEmpty ? response.data : null;
  }

  // Lấy thống kê bảo trì
  Future<AssetStatisticMaintenance> getMaintenanceStatistic() async {
    final json = await ApiService.call().getMaintenanceStatistic();
    return AssetStatisticMaintenance.fromJson(json.data!.toJson());
  }

  Future<List<MaintenanceGroup>?> getMaintenanceUnitList() async {
    final json = await ApiService.call().getMaintenanceUnitList();
    final response = MaintenanceResponse.fromJson(json);
    return response.data != null && response.data!.isNotEmpty ? response.data : null;
  }

  // Lấy thống kê hoạt động
  Future<AssetActivityChartData> getApprovalRequestSummary(DateTime startDate, DateTime endDate) async {
    final body = {
      "start_date": formatDate(startDate),
      "end_date": formatDate(endDate),
    };
    final result = await ApiService.call().getApprovalRequestSummary(body);
    // return null;
    return result.result!.data;
  }

  Future<List<AssetActivityGroup>> getApprovalRequestList(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final body = {
      "start_date": formatDate(startDate),
      "end_date": formatDate(endDate),
    };

    final response = await ApiService.call().getApprovalRequestList(body);

    return response.result?.groups ?? [];
  }

  String formatDate(DateTime date) {
    return date.toIso8601String().split('T').first;
  }

//Chi tiết
  Future<ListAssetsModel?> getAssetListByUnitID({
    int? currentPage,
    int? pageSize,
    int? unitId,
    String? keyword,
  }) async {
    final k = (keyword ?? '').trim();
    final Map<String, dynamic> requestBody = {
      "page": currentPage,
      "page_size": pageSize,
      "don_vi_so_huu_id": unitId,
    };
    try {
      final response = await ApiService.call().listAssetsByUnitId(requestBody);
      if (response == null) return null;
      var data = ListAssetsModel.fromJson(response);

      if (k.isNotEmpty) {
        final filtered = data.result?.data?.where((item) {
          final name = item.name?.toLowerCase() ?? '';
          final code = item.assetCode?.toLowerCase() ?? '';
          return name.contains(k.toLowerCase()) || code.contains(k.toLowerCase());
        }).toList();

        data.result?.data?.clear();
        data.result?.data?.addAll(filtered ?? []);
      }
      return data;
    } catch (e) {
      return null;
    }
  }
}
