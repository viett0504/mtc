import 'package:base_getx/common/widget/snackbar_utils.dart';
import 'package:base_getx/core/models/inventory/asset_inventory_line.dart';
import 'package:base_getx/core/repository/asset_inventory_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetInventoryListLineController extends GetxController {
  static AssetInventoryListLineController get call => Get.find();

  final AssetInventorySheetRepository _repository = AssetInventorySheetRepository.call;

  // Observable variables
  final RxList<AssetInventoryLine> inventoryLines = <AssetInventoryLine>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Filter states
  final RxString selectedStateFilter = 'all'.obs; // all | not_inventoried | active | lost

  int? inventoryId;

  @override
  void onInit() {
    super.onInit();
    // Get inventory ID from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    inventoryId = args?['inventoryId'];

    if (inventoryId != null) {
      fetchInventoryLines(inventoryId!);
    }
  }

  Future<void> fetchInventoryLines(int id) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _repository.getInventoryListLine(id);

      if (response.status == 'success') {
        inventoryLines.clear();
        inventoryLines.addAll(response.data);

        inventoryLines.refresh();

        if (selectedStateFilter.value != 'all') {
          selectedStateFilter.refresh();
        }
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

  /// Refresh data
  Future<void> refreshData() async {
    if (inventoryId != null) {
      await fetchInventoryLines(inventoryId!);
    }
  }

  /// Get filtered lines based on state
  List<AssetInventoryLine> get filteredLines {
    if (selectedStateFilter.value == 'all') {
      return inventoryLines;
    }
    return inventoryLines.where((line) => line.state == selectedStateFilter.value).toList();
  }

  /// Get statistics
  int get totalAssets => inventoryLines.length;

  int get notInventoriedCount => inventoryLines.where((line) => line.state == 'not_inventoried').length;

  int get activeCount => inventoryLines.where((line) => line.state == 'in_use').length;

  int get lostCount => inventoryLines.where((line) => line.state == 'lost').length;

  int get discrepancyCount => inventoryLines.where((line) => line.hasDiscrepancy).length;

  /// Filter by state
  void filterByState(String state) {
    selectedStateFilter.value = state;
  }

  /// Clear filter
  void clearFilter() {
    selectedStateFilter.value = 'all';
  }

  // ========== BỔ SUNG: FOCUS MANAGEMENT ==========

  /// ID của line đang được focus
  final Rxn<int> focusedLineId = Rxn<int>();

  /// Set focus to a specific line
  void setFocus(int lineId) {
    focusedLineId.value = lineId;
  }

  /// Clear focus (unfocus all)
  void clearFocus() {
    focusedLineId.value = null;
  }

  /// Check if a line is focused
  bool isFocused(int lineId) {
    return focusedLineId.value == lineId;
  }

  /// Update inventory line state
  Future<void> updateLineState(int lineId, String newState) async {
    try {
      final Map<String, dynamic> requestData = {
        'state': newState,
      };
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(),
        ),
        barrierDismissible: false,
      );
      await _repository.updateAssetStatus(lineId, requestData);
      await Future.delayed(const Duration(milliseconds: 500));
      refreshData();
      Get.back();
      clearFocus();
      SnackbarUtils.showSuccess('Đã cập nhật trạng thái tài sản');
    } catch (e) {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      //   SnackbarUtils.showError('Không thể cập nhật trạng thái: $e');
    }
  }

  void cancelEdit() {
    clearFocus();
  }
}
