import 'package:base_getx/core/models/inventory/asset_inventory_sheet.dart';
import 'package:base_getx/core/repository/asset_inventory_sheet.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory/utils/asset_inventory_sheet.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory/widgets/inventory_card.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class InventoryController extends GetxController {
  static InventoryController get call => Get.find();

  final AssetInventorySheetRepository _repository = AssetInventorySheetRepository.call;

  // Observable variables
  final RxList<InventoryItem> inventoryList = <InventoryItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final Rx<Pagination?> pagination = Rx<Pagination?>(null);
  final RxString errorMessage = ''.obs;

  // Filter parameters
  final RxInt currentPage = 1.obs;
  final RxString selectedState = ''.obs;
  final Rx<DateTime?> startDate = Rx<DateTime?>(null);
  final Rx<DateTime?> endDate = Rx<DateTime?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchInventorySheets();
  }

  /// Fetch inventory sheets with filters
  Future<void> fetchInventorySheets({
    bool isRefresh = false,
    bool isLoadMore = false,
  }) async {
    try {
      if (isRefresh) {
        currentPage.value = 1;
        inventoryList.clear();
        errorMessage.value = '';
      }

      if (isLoadMore) {
        isLoadingMore.value = true;
      } else {
        isLoading.value = true;
      }
      EasyLoading.show();

      // Call API
      final response = await _repository.getAssetInventorySheets(
        startDate: startDate.value != null ? _formatDateToString(startDate.value!) : null,
        endDate: endDate.value != null ? _formatDateToString(endDate.value!) : null,
        state: selectedState.value.isNotEmpty ? selectedState.value : null,
        page: currentPage.value,
        pageSize: 20,
      );

      // Process response
      if (response.status == 'success') {
        final items = response.data.map((sheet) => sheet.toInventoryItem()).toList();

        if (isLoadMore) {
          inventoryList.addAll(items);
        } else {
          inventoryList.value = items;
        }

        pagination.value = response.pagination;
      } else {
        errorMessage.value = 'Không thể tải dữ liệu';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || isLoading.value) return;

    final paginationData = pagination.value;
    if (paginationData == null || paginationData.nextPage == 0) return;

    currentPage.value = paginationData.nextPage;
    await fetchInventorySheets(isLoadMore: true);
  }

  /// Refresh data
  Future<void> refreshData() async {
    await fetchInventorySheets(isRefresh: true);
  }

  /// Filter by state
  void filterByState(String state) {
    selectedState.value = state;
    fetchInventorySheets(isRefresh: true);
  }

  /// Filter by date range
  void filterByDateRange(DateTime? start, DateTime? end) {
    startDate.value = start;
    endDate.value = end;
    fetchInventorySheets(isRefresh: true);
  }

  /// Clear all filters
  void clearFilters() {
    selectedState.value = '';
    startDate.value = null;
    endDate.value = null;
    fetchInventorySheets(isRefresh: true);
  }

  /// Format DateTime to String (YYYY-MM-DD)
  String _formatDateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Check if has more data
  bool get hasMore {
    final paginationData = pagination.value;
    return paginationData != null && paginationData.nextPage > 0;
  }

  /// Get total records info
  String get totalRecordsInfo {
    final paginationData = pagination.value;
    if (paginationData == null) return '';
    return 'Tổng: ${paginationData.totalRecords} phiếu | Trang ${paginationData.currentPage}/${paginationData.totalPages}';
  }

  /// Get current filter summary
  String get filterSummary {
    List<String> filters = [];

    if (selectedState.value.isNotEmpty) {
      filters.add(_getStateLabel(selectedState.value));
    }

    if (startDate.value != null && endDate.value != null) {
      filters.add(
        '${_formatDateDisplay(startDate.value!)} - ${_formatDateDisplay(endDate.value!)}',
      );
    } else if (startDate.value != null) {
      filters.add('Từ ${_formatDateDisplay(startDate.value!)}');
    } else if (endDate.value != null) {
      filters.add('Đến ${_formatDateDisplay(endDate.value!)}');
    }

    return filters.isEmpty ? 'Tất cả' : filters.join(' • ');
  }

  String _getStateLabel(String state) {
    switch (state) {
      case 'draft':
        return 'Nháp';
      case 'in_progress':
        return 'Đang thực hiện';
      case 'submitted':
        return 'Đã nộp';
      case 'approved':
        return 'Đã phê duyệt';
      case 'done':
        return 'Hoàn tất';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return state;
    }
  }

  String _formatDateDisplay(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
