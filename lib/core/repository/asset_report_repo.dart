import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/asset_report/asset_report_items_model.dart';
import 'package:base_getx/core/models/asset_report/expense_report/expense_model.dart';
import 'package:base_getx/core/models/asset_report/inspect_report/inspect_model.dart';
import 'package:base_getx/core/models/asset_report/maintenance_report/maintenance_model.dart';
import 'package:base_getx/core/models/asset_report/regular_maintenance_report/regular_maintenance_model.dart';
import 'package:base_getx/core/models/asset_report/request_report/request_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

class AssetReportRepository  {
  static AssetReportRepository get call => Injection.locator<AssetReportRepository>();

  // Bao cao tai san
  Future<AssetReport?> fetchAssetReport(String keyword) async {
    try{
      final response = await ApiService.call().getAssetsByKeyword(keyword);
      if (response == null) return null;
      var data = AssetReport.fromJson(response);
      return data;
    }catch(e){
      return null;
    }
  }

  //Bao cao chi phi
  Future<MaintenanceExpense?> getExpense({DateTime? date_to, DateTime? date_from}) async {
    final query = <String, dynamic>{};

    if (date_to != null) query['date_to'] = date_to;
    if (date_from != null) query['date_from'] = date_from;
    try {
      final res = await ApiService.call().getExpense(query);
      if(res == null) return null;
      final model = ExpenseModel.fromJson(res);

      return model.maintenanceExpense?.isNotEmpty == true
          ? model.maintenanceExpense!.first
          : null;
    } catch(e) {
        return null;
    }
}

  //Bao cao kiem tra
  Future<RegularMaintenance?> getRegularMaintenance({String? location, DateTime? date_to, DateTime? date_from}) async  {
    final query = <String, dynamic>{};

    if (location != null) query['location'] = location;
    if (date_to != null) query['date_to'] = date_to;
    if (date_from != null) query['date_from'] = date_from;

    try {
      final response = await ApiService.call().getRegularMaintenanceByLocation(query);
      if(response == null) return null;

      final model = RegularMaintenanceModel.fromJson(response);
      return model.regularMaintenance?.isNotEmpty == true
          ? model.regularMaintenance!.first
          : null;
    } catch(e) {
      return null;
    }
  }

  //Bao cao kiem tra
  Future<MaintenanceCheck?> getInspect({String? unit, DateTime? date_to, DateTime? date_from}) async  {
    final query = <String, dynamic>{};

    if (unit != null) query['unit'] = unit;
    if (date_to != null) query['date_to'] = date_to;
    if (date_from != null) query['date_from'] = date_from;

    try {
      final response = await ApiService.call().getInspect(query);
      if(response == null) return null;

      final model = InspectModel.fromJson(response);
      return model.maintenanceCheck?.isNotEmpty == true
          ? model.maintenanceCheck!.first
          : null;
    } catch(e) {
      return null;
    }
  }

  //Bao cao yeu cau
  Future<ReportRequest?> getReportRequest({String? location, String? unit, DateTime? date_to, DateTime? date_from}) async {

    final query = <String, dynamic>{};

    if (unit != null) query['unit'] = unit;
    if (date_to != null) query['date_to'] = date_to;
    if (date_from != null) query['date_from'] = date_from;
    if (location != null) query['location'] = location;

    try {
        final response = await ApiService.call().getRequest(query);

        if(response == null) return null;
        final model = RequestModel.fromJson(response);
        return model.reportRequest?.isNotEmpty == true
            ? model.reportRequest!.first
            : null;

    } catch(e)  {
      return null;
    }
  }
  // Bao cao hieu suat bao tri
  Future<MaintenanceRequest?> getReportMaintenance({String? unit, DateTime? date_to, DateTime? date_from}) async {
      final query = <String, dynamic>{};
      if (unit != null) query['unit'] = unit;
      if (date_to != null) query['date_to'] = date_to;
      if (date_from != null) query['date_from'] = date_from;
    try {
      final response = await ApiService.call().getMaintenance(query);

      if(response == null) return null;
      final model = MaintenanceModel.fromJson(response);
      return model.allRequests?.isNotEmpty == true
          ? model.allRequests!.first
          : null;
    } catch(e) {
      return null;
    }
  }


}