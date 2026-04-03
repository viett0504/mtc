// File: inventory_detail_controller.dart
import 'package:base_getx/core/models/inventory/asset_inventory_sheet.dart';
import 'package:base_getx/core/repository/asset_inventory_sheet.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory/controller/inventory_controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class InventoryDetailController extends GetxController {
  final AssetInventorySheetRepository _repository = AssetInventorySheetRepository.call;

  // Observable variables
  final Rx<AssetInventorySheetDetail?> inventoryDetail = Rx<AssetInventorySheetDetail?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isApproving = false.obs;
  final RxString errorMessage = ''.obs;
  final selectedInventoryValue = 0.obs;

  int? inventoryId;
  String? projectUnitId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    inventoryId = args?['inventoryId'];
    if (inventoryId != null) {
      fetchInventoryDetail(inventoryId!);
    }
  }

  Future<void> fetchInventoryDetail(int id) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _repository.getInventorySheetDetail(id);

      if (response.status == 'success') {
        inventoryDetail.value = response.data;
      } else {
        errorMessage.value = 'Không thể tải dữ liệu';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Lỗi',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    if (inventoryId != null) {
      await fetchInventoryDetail(inventoryId!);
    }
  }

  StatusType getStatusType(String state) {
    switch (state) {
      case 'draft':
        return StatusType.draft;
      case 'in_progress':
        return StatusType.inProgress;
      case 'submitted':
        return StatusType.submitted;
      case 'approved':
        return StatusType.approved;
      case 'done':
        return StatusType.done;
      case 'cancelled':
        return StatusType.cancelled;
      default:
        return StatusType.draft;
    }
  }

  Future<void> updateValue(int value) async {
    selectedInventoryValue.value = value;
  }

  Future<void> approveAssetInventory(int inventoryId) async {
    if (isApproving.value) return;

    EasyLoading.show();
    try {
      isApproving.value = true;

      final res = await _repository.approveAssetInventory(inventoryId);

      final result = res['result'];
      final status = (result is Map) ? result['status']?.toString() : null;
      final message = (result is Map) ? (result['message'] ?? '').toString() : '';

      if (status == 'error') {
        EasyLoading.showToast(
          message.isNotEmpty ? message : 'Không thể phê duyệt phiếu',
          toastPosition: EasyLoadingToastPosition.center,
        );
        return;
      }

      EasyLoading.showToast(
        message.isNotEmpty ? message : 'Phiếu đã được phê duyệt',
        toastPosition: EasyLoadingToastPosition.center,
      );

      Get.back();
      if(Get.isRegistered<InventoryController>()) {
        await InventoryController.call.fetchInventorySheets();
      }

    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '').trim();
      EasyLoading.showToast(
        msg.isNotEmpty ? msg : 'Yêu cầu thất bại',
        toastPosition: EasyLoadingToastPosition.center,
      );
    } finally {
      EasyLoading.dismiss();
      isApproving.value = false;
    }
  }

  Future<void> rejectAssetInventory(int inventoryId, String reason) async {
    EasyLoading.show();
    try {
      final response = await _repository.rejectAssetInventory(inventoryId, reason);
      final result = response['result'];
      final status = result?['status']?.toString().toLowerCase();
      if (status == 'success') {
        final message = result?['message'] ?? 'Thành công';
        EasyLoading.showSuccess(message);
        Get.back();
        if(Get.isRegistered<InventoryController>()) {
          await InventoryController.call.fetchInventorySheets();
        }
      } else {
        final message = result?['message'] ?? 'Đã xảy ra lỗi';
        EasyLoading.showError(message);
      }
    } catch (e) {
      EasyLoading.showError(e.toString());
    }
  }
  Future<void> submitAssetInventory(int inventoryId) async {
    EasyLoading.show();
    try {
      final response = await _repository.submitAssetInventory(inventoryId);
      final result = response['result'];
      final status = result?['status']?.toString().toLowerCase();
      if (status == 'success') {
        final message = result?['message'] ?? 'Thành công';
        EasyLoading.showSuccess(message);
        Get.back();
        if(Get.isRegistered<InventoryController>()) {
          await InventoryController.call.fetchInventorySheets();
        }
      } else {
        final message = result?['message'] ?? 'Đã xảy ra lỗi';
        EasyLoading.showError(message);
      }
    } catch (e) {
      EasyLoading.showError(e.toString());
    }
  }
}

// File: widgets/status_row_card.dart
enum StatusType {
  draft,
  inProgress,
  submitted,
  approved,
  done,
  cancelled,
}