import 'dart:async';

import 'package:base_getx/core/models/asset_dashboard/asset_activity_chart_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_maintenance.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_unit_model.dart';
import 'package:base_getx/core/models/asset_dashboard/dashboard_activity.dart';
import 'package:base_getx/core/models/asset_dashboard/maintenance_unit_model.dart';
import 'package:base_getx/core/repository/asset_repo.dart';
import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/models/list_assets/list_assets_model.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AssetDashboardController extends GetxController {
  static AssetDashboardController get call => Get.find();

  //Tài sản
  final assetStatisticData = Rxn<AssetStatistic>();
  final assetUnitGroups = <AssetUnitGroup>[].obs;

  //Bảo trì
  final maintenanceUnitGroups = <MaintenanceGroup>[].obs;
  final maintenanceStatistic = Rxn<AssetStatisticMaintenance>();

  final RefreshController refreshController = RefreshController();
  final RxString errorMessage = ''.obs;
  final RxInt unitId = 0.obs;
  final RxList<Datum> assetDetail = <Datum>[].obs;
  Timer? _debounce;

  // Tách biệt các biến loading cho từng phần
  final isDashboardLoading = true.obs;
  final isUnitListLoading = true.obs;
  final isAssetDetailLoading = true.obs;

  final isApprovalSummaryLoading = true.obs;
  final isApprovalListLoading = true.obs;

  final approvalRequestList = <AssetActivityGroup>[].obs;
  final approvalRequestSummary = Rxn<AssetActivityChartData>();

  // Observable cho start và end date (String để hiển thị UI)
  final startDate = ''.obs;
  final endDate = ''.obs;

  // DateTime objects cho internal processing và truyền vào dialog
  final Rx<DateTime> startDateTime = DateTime.now().obs;
  final Rx<DateTime> endDateTime = DateTime.now().obs;

  AssetRepository get _assetRepository => AssetRepository.call;

  int _currentPage = 1;
  bool _isLastPage = false;
  final int _pageSize = 10;

  final RxString _searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeDateRange();
    _initializeData();
  }

  // Khởi tạo date range mặc định: 3 tháng từ tháng hiện tại
  void _initializeDateRange() {
    final now = DateTime.now();

    // Start date: Ngày đầu tháng hiện tại
    startDateTime.value = DateTime(now.year, now.month, 1);

    // End date: Cuối tháng thứ 3 (tháng hiện tại + 2)
    final thirdMonth = DateTime(now.year, now.month + 3, 0); // Ngày cuối của tháng thứ 3
    endDateTime.value = thirdMonth;

    // Format để hiển thị UI
    startDate.value = DateFormat('MM.yyyy').format(startDateTime.value);
    endDate.value = DateFormat('MM.yyyy').format(endDateTime.value);
  }

  // Gọi tất cả API song song và chỉ dismiss loading 1 lần khi tất cả hoàn thành
  Future<void> _initializeData() async {
    if (!Get.testMode) EasyLoading.show();
    try {
      await Future.wait([
        fetchAssetDashboard(),
        fetchInfoUnit(),
        fetchMaintenanceStatistic(),
        fetchMaintenanceUnitList(),
        fetchApprovalRequestSummary(),
        fetchApprovalRequestList(),
      ]);
    } finally {
      if (!Get.testMode) EasyLoading.dismiss();
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> fetchAssetDashboard() async {
    try {
      isDashboardLoading.value = true;

      final result = await _assetRepository.getAssetStatistic();
      assetStatisticData.value = result;
    } finally {
      isDashboardLoading.value = false;
    }
  }

  Future<void> fetchInfoUnit() async {
    try {
      isUnitListLoading.value = true;
      final result = await _assetRepository.getInfoUnit();
      assetUnitGroups.assignAll(result ?? []);
    } finally {
      isUnitListLoading.value = false;
    }
  }

  Future<void> refreshListController() async {
    await Future.wait([
      fetchAssetDashboard(),
      fetchInfoUnit(),
    ]);
  }

  // ============= BẢO TRÌ =============

  /// Lấy dữ liệu thống kê tài sản cho bảo trì
  Future<void> fetchMaintenanceStatistic() async {
    try {
      isDashboardLoading.value = true;
      final result = await _assetRepository.getMaintenanceStatistic();
      maintenanceStatistic.value = result;
    } finally {
      isDashboardLoading.value = false;
    }
  }

  /// Lấy danh sách đơn vị cho bảo trì
  Future<void> fetchMaintenanceUnitList() async {
    try {
      isUnitListLoading.value = true;
      final result = await _assetRepository.getMaintenanceUnitList();
      maintenanceUnitGroups.assignAll(result ?? []);
    } finally {
      isUnitListLoading.value = false;
    }
  }

  /// Làm mới dữ liệu bảo trì
  Future<void> refreshMaintenanceData() async {
    await Future.wait([
      fetchMaintenanceStatistic(),
      fetchMaintenanceUnitList(),
    ]);
  }

  // ====================================

  // THÊM: Validation để đảm bảo chỉ chọn đúng 3 tháng
  void updateDateRange(DateTime start, DateTime end) {
    // Tính số tháng giữa start và end
    final monthDiff = (end.year - start.year) * 12 + (end.month - start.month) + 1;

    // Nếu không phải 3 tháng, điều chỉnh end date
    if (monthDiff != 3) {
      // Tự động điều chỉnh end date thành tháng thứ 3 kể từ start
      end = DateTime(start.year, start.month + 3, 0);
    }

    startDateTime.value = start;
    endDateTime.value = end;

    // Format thành MM.yyyy
    startDate.value = '${start.month.toString().padLeft(2, '0')}.${start.year}';
    endDate.value = '${end.month.toString().padLeft(2, '0')}.${end.year}';
  }

  //Chi tiết tài sản=========================================>

  void initWithLocation(int id) {
    unitId.value = id;
    getAssetsById(isInitialLoad: true);
  }

  Future<void> getAssetsById({bool isInitialLoad = false}) async {
    if (isInitialLoad) {
      _currentPage = 1;
      _isLastPage = false;
      assetDetail.clear();
    }

    if (_isLastPage && !isInitialLoad) {
      refreshController.loadNoData();
      return;
    }
    isAssetDetailLoading.value = true;
    try {
      final listAssetsModel = await _assetRepository.getAssetListByUnitID(
        currentPage: _currentPage,
        pageSize: _pageSize,
        unitId: unitId.value,
        keyword: _searchQuery.value.toLowerCase(),
      );
      final List<Datum> newAssets = listAssetsModel?.result?.data ?? [];

      if (isInitialLoad) {
        assetDetail.assignAll(newAssets);
      } else {
        assetDetail.addAll(newAssets);
      }

      final pagination = listAssetsModel?.result?.pagination;
      if (pagination == null || pagination.currentPage! >= pagination.totalPages!) {
        _isLastPage = true;
        refreshController.loadNoData();
      } else {
        _currentPage++;
        refreshController.loadComplete();
      }
    } on DioException catch (e) {
      errorMessage.value = 'Lỗi mạng vui lòng thử load lại';
      refreshController.refreshFailed();
      refreshController.loadFailed();
    } catch (e) {
      errorMessage.value = 'Đã xảy ra lỗi không mong muốn: $e';
      refreshController.refreshFailed();
      refreshController.loadFailed();
    } finally {
      isAssetDetailLoading.value = false;
    }
  }

  void handleSearch(String query) {
    final trimmedQuery = query.trim();
    if (_searchQuery.value == trimmedQuery) return;
    _debounce?.cancel();
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchQuery.value = trimmedQuery;
      getAssetsById(isInitialLoad: true);
    });
  }

  Future<void> refreshListControllerDetail() async {
    await getAssetsById(isInitialLoad: true);
  }

  void loadMore() => getAssetsById();

  //=====================Hoạt động===================================>
//   String getApiStartDate() {
//     return DateFormat('yyyy-MM-dd').format(startDateTime.value);
//   }

//   String getApiEndDate() {
//     return DateFormat('yyyy-MM-dd').format(endDateTime.value);
//   }
  Future<void> fetchApprovalRequestSummary() async {
    try {
      isApprovalSummaryLoading.value = true;
      final result = await _assetRepository.getApprovalRequestSummary(
        startDateTime.value,
        endDateTime.value,
      );
      approvalRequestSummary.value = result;
    } finally {
      isApprovalSummaryLoading.value = false;
    }
  }

  /// Lấy danh sách approval request
  Future<void> fetchApprovalRequestList() async {
    try {
      isApprovalListLoading.value = true;
      final result = await _assetRepository.getApprovalRequestList(
        startDateTime.value,
        endDateTime.value,
      );
      approvalRequestList.assignAll(result ?? []);
    } finally {
      isApprovalListLoading.value = false;
    }
  }

  /// Làm mới toàn bộ dữ liệu approval request
  Future<void> refreshApprovalRequestData() async {
    await Future.wait([
      fetchApprovalRequestSummary(),
      fetchApprovalRequestList(),
    ]);
  }
}
