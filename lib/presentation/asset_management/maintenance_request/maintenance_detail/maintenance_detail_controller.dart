import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_request_controller.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:get/get.dart';

class MaintenanceDetailController extends GetxController {
  final int maintenanceRequestId;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final ApiService _apiService = ApiService.call();

  late final MaintenanceRequestController _maintenanceRequestCtrl;

  MaintenanceDetailController({required this.maintenanceRequestId});

  @override
  void onInit() {
    super.onInit();

    // dùng lại controller detail ticket theo tag để refresh
    final tag = maintenanceRequestId.toString();
    _maintenanceRequestCtrl = Get.isRegistered<MaintenanceRequestController>(tag: tag)
        ? Get.find<MaintenanceRequestController>(tag: tag)
        : Get.put(MaintenanceRequestController(), tag: tag);
  }

  Future<void> updateMaintenanceWorkRequest({
    required int workItemId,
    required int systemRegistryId,
    String? state,
    String? problem,
    String? cause,
    String? solution,
    String? conclusion,
    String? notes,
    List<String>? imageBeforeMaintenance,
    List<String>? imageAfterMaintenance,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final requestBody = <String, dynamic>{
        'system_registry_id': systemRegistryId,
        'problem': problem ?? '',
        'cause': cause ?? '',
        'solution': solution ?? '',
        'conclusion': conclusion ?? '',
        'notes': notes ?? '',
      };

      if (state != null) {
        requestBody['state'] = state;
      }

      // ✅ BEFORE: list<Map> để backend .get(...)
      if (imageBeforeMaintenance != null) {
        if (imageBeforeMaintenance.isEmpty) {
          requestBody['image_before_maintenance'] = [];
        } else {
          requestBody['image_before_maintenance'] = List.generate(
            imageBeforeMaintenance.length,
                (i) => {
              'datas': imageBeforeMaintenance[i],
            },
          );
        }
      }

      // ✅ AFTER
      if (imageAfterMaintenance != null) {
        if (imageAfterMaintenance.isEmpty) {
          requestBody['image_after_maintenance'] = [];
        } else {
          requestBody['image_after_maintenance'] = List.generate(
            imageAfterMaintenance.length,
                (i) => {
              'datas': imageAfterMaintenance[i],
            },
          );
        }
      }

      print('DEBUG: update workId=$workItemId keys=${requestBody.keys.toList()}');

      await _apiService.updateMaintenanceWorkRequestV2(workItemId, requestBody);

      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        'Cập nhật công việc bảo trì thành công!',
        SnackbarType.success,
      );

      // ✅ refresh lại detail ticket theo hàm bạn muốn dùng
      await _maintenanceRequestCtrl.getMaintenanceRequestDetail(maintenanceRequestId);
    } catch (e) {
      errorMessage.value = e.toString();
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        'Lỗi khi cập nhật: $e',
        SnackbarType.error,
      );
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }
}