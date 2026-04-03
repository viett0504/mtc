import 'package:base_getx/core/models/filter_asset/list_filter_asset_model.dart';
import 'package:base_getx/core/models/list_assets/list_assets_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AssetManagementController extends GetxController {
  // BỎ HẾT .obs - Dùng biến thường
  List<Datum> assets = [];
  List<Datum> filteredAssets = [];
  bool isLoading = true;
  String errorMessage = '';
  String selectedTag = 'Tất cả';
  String _searchQuery = '';

  List<FilterModel> filterOwnerUnits = [FilterModel(id: -1, name: 'Tất cả')];
  List<FilterModel> filterTypeOfAssets = [FilterModel(id: -1, name: 'Tất cả')];
  List<FilterModel> filterLocations = [FilterModel(id: -1, name: 'Tất cả')];

  final List<FilterModel> allTypeOfAssets = [FilterModel(id: -1, name: 'Tất cả')];
  final List<FilterModel> allOwnerUnits = [FilterModel(id: -1, name: 'Tất cả')];
  final List<FilterModel> allLocations = [FilterModel(id: -1, name: 'Tất cả')];

  FilterModel assetOwnerSelected = FilterModel(id: -1, name: 'Tất cả');
  FilterModel assetsTypesSelected = FilterModel(id: -1, name: 'Tất cả');
  FilterModel assetLocationSelected = FilterModel(id: -1, name: 'Tất cả');

  final RefreshController refreshController = RefreshController();
  int _currentPage = 1;
  bool _isLastPage = false;
  final int _pageSize = 10;

  final ApiService _apiService = ApiService.call();

  @override
  void onInit() {
    super.onInit();
    fetchAssets(isInitialLoad: true);
    fetchFilterAssetOwners();
    fetchFilterAssetTypes();
    fetchFilterAssetLocations();
  }

  @override
  void onClose() {
    refreshController.dispose();
    super.onClose();
  }

  Future<void> fetchAssets({bool isInitialLoad = false}) async {
    if (isInitialLoad) {
      EasyLoading.show();
      isLoading = true;
      _currentPage = 1;
      _isLastPage = false;
      assets.clear();
      update(); // Cập nhật UI
    }

    if (_isLastPage && !isInitialLoad) {
      refreshController.loadNoData();
      EasyLoading.dismiss();
      return;
    }

    try {
      errorMessage = '';
      final requestBody = {
        "page": _currentPage,
        "page_size": _pageSize,
        if (_searchQuery.isNotEmpty) "asset_code": _searchQuery,
        if (selectedTag != 'Tất cả') "location_name": selectedTag,
        if (assetsTypesSelected.id != -1) "parent_id": assetsTypesSelected.id,
        if (assetLocationSelected.id != -1) "vi_tri_id": assetLocationSelected.id,
        if (assetOwnerSelected.id != -1) "don_vi_so_huu_id": assetOwnerSelected.id,
      };

      final response = await _apiService.listAssetsByUnitId(requestBody);

      final listAssetsModel = ListAssetsModel.fromJson(response);
      final List<Datum> newAssets = listAssetsModel.result?.data ?? [];

      if (isInitialLoad) {
        assets.clear();
        assets.addAll(newAssets);
      } else {
        assets.addAll(newAssets);
      }

      final pagination = listAssetsModel.result?.pagination;
      if (pagination == null || pagination.currentPage! >= pagination.totalPages!) {
        _isLastPage = true;
        refreshController.loadNoData();
      } else {
        _currentPage++;
        refreshController.loadComplete();
      }

      applyFilters();
      refreshController.refreshCompleted();
    } on DioException catch (e) {
      errorMessage = 'Lỗi mạng vui lòng thử load lại';
      refreshController.refreshFailed();
      refreshController.loadFailed();
      debugPrint("DioException: $e");
    } catch (e) {
      errorMessage = 'Đã xảy ra lỗi không mong muốn: $e';
      refreshController.refreshFailed();
      refreshController.loadFailed();
      debugPrint("Error: $e");
    } finally {
      if (isInitialLoad) {
        isLoading = false;
        EasyLoading.dismiss();
      }
      update(); // Cập nhật UI
    }
  }

  Future<void> fetchFilterAssetOwners() async {
    try {
      final response = await _apiService.getAssetOwnerUnit();
      if (response.status == 'success') {
        filterOwnerUnits.addAll(response.data ?? []);
        allOwnerUnits.addAll(response.data ?? []);
        update();
      }
    } catch (e) {
      debugPrint("Error fetch asset Owners: $e");
    }
  }

  Future<void> fetchFilterAssetTypes() async {
    try {
      final response = await _apiService.getAssetGroupTypes();
      if (response.status == 'success') {
        filterTypeOfAssets.addAll(response.data ?? []);
        allTypeOfAssets.addAll(response.data ?? []);
        update();
      }
    } catch (e) {
      debugPrint("Error fetch asset types: $e");
    }
  }

  Future<void> fetchFilterAssetLocations() async {
    try {
      final response = await _apiService.getAssetLocations();
      if (response.status == 'success') {
        filterLocations.addAll(response.data ?? []);
        allLocations.addAll(response.data ?? []);
        update();
      }
    } catch (e) {
      debugPrint("Error fetch asset locations: $e");
    }
  }

  void clearFilter() {
    assetsTypesSelected = FilterModel(id: -1, name: 'Tất cả');
    assetLocationSelected = FilterModel(id: -1, name: 'Tất cả');
    assetOwnerSelected = FilterModel(id: -1, name: 'Tất cả');
    update();
  }

  bool isAppliedFilter() {
    return assetsTypesSelected.id != -1 || assetLocationSelected.id != -1 || assetOwnerSelected.id != -1;
  }

  bool isAssetGroupFilterApplied() {
    return false;
  }

  bool isAssetCodeFilterApplied() {
    return false;
  }

  void applyFilters() {
    filteredAssets = List.from(assets);
    update(); // Cập nhật UI
  }

  Future<void> onRefresh() async {
    await fetchAssets(isInitialLoad: true);
  }

  Future<void> loadMore() async {
    await fetchAssets();
  }

  void filterByTag(String tag) {
    if (selectedTag == tag) return;
    selectedTag = tag;
    fetchAssets(isInitialLoad: true);
  }

  void handleSearch(String query) {
    final trimmedQuery = query.trim();
    if (_searchQuery == trimmedQuery) return;
    _searchQuery = trimmedQuery;

    // Debounce với Future.delayed
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchQuery == trimmedQuery) {
        fetchAssets(isInitialLoad: true);
      }
    });
  }

  String get searchQuery => _searchQuery;
}
