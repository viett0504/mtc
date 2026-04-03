import 'package:base_getx/core/models/maintenance_request/maintenance_request_detail_model.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_model.dart';
import 'package:base_getx/core/repository/maintenance_request_repo.dart';

import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class MaintenanceRequestController extends GetxController {

  static MaintenanceRequestController get call => Get.find();

  MaintenanceRequestRepository repo = MaintenanceRequestRepository.call;
  final isLoading = false.obs;
  final error = RxnString();
  final RxList<MaintenanceRequestDatum> data = <MaintenanceRequestDatum>[].obs;
  final detail = Rxn<MaintenanceRequestDetailData>();


  Future<void> getMaintenanceRequestList(String state) async {
    try {
      isLoading.value = true;
      error.value = null;

      final res = await repo.getMaintenanceRequestList(state);
      data.assignAll(res);
    } catch(e)  {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> getMaintenanceRequestDetail(int id) async {
    try {
      print('📋 [Controller] Loading detail for ID: $id');
      isLoading.value = true;
      error.value = null;

      final response = await repo.getMaintenanceRequestDetail(id);
      print('📋 [Controller] Repository returned: ${response != null ? "Data" : "Null"}');
      
      if (response != null) {
        print('📋 [Controller] Detail name: ${response.name}');
        print('📋 [Controller] Equipment: ${response.equipmentId?.name}');
        print('📋 [Controller] Schedule: ${response.scheduleId?.name}');
      }
      
      detail.value = response;
    } catch (e, stackTrace) {
      print('📋 [Controller] Error loading detail: $e');
      print('📋 [Controller] Stack trace: $stackTrace');
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

}
