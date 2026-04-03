import 'package:base_getx/core/models/Assets_time/asset_time_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AssetUptimeController extends GetxController {
  final RxList<Datum> _assets = <Datum>[].obs;
  final RxList<Datum> filteredAssets = <Datum>[].obs;

  final RxBool isLoading = false.obs;

  final RxString _searchQuery = ''.obs;
  final RxString selectedTag = 'Tất cả'.obs;

  final RefreshController refreshController = RefreshController();

  int currentPage = 1;
  final int pageSize = 10;
  bool isLastPage = false;
  String lastQuery = '';

  @override
  void onInit() {
    super.onInit();
    fetchAssetUptimeList(isInitialLoad: true);
  }

  @override
  void onClose() {
    refreshController.dispose();
    super.onClose();
  }

  void updateAssetInList(Datum updatedAsset) {
    final index = _assets.indexWhere((asset) => asset.id == updatedAsset.id);
    if (index != -1) {
      _assets[index] = updatedAsset;
    }
    final filteredIndex = filteredAssets.indexWhere((asset) => asset.id == updatedAsset.id);
    if (filteredIndex != -1) {
      filteredAssets[filteredIndex] = updatedAsset;
    }
  }

  Future<void> fetchAssetUptimeList({bool isInitialLoad = true}) async {
    if (isInitialLoad) {
      isLoading.value = true;
      currentPage = 1;
      isLastPage = false;
      _assets.clear();
      filteredAssets.clear();
    }

    try {
      final apiService = ApiService.call();
      dynamic response;
      lastQuery = _searchQuery.value;

      if (lastQuery.isNotEmpty) {
        response = await apiService.searchAssetTime({
          'asset_code': lastQuery,
          'page': currentPage,
          'page_size': pageSize,
          if (selectedTag.value != 'Tất cả') 'location_name': selectedTag.value,
        });
      } else {
        response = await apiService.listAssetTime({
          'page': currentPage,
          'page_size': pageSize,
          if (selectedTag.value != 'Tất cả') 'location_name': selectedTag.value,
        });
      }

      if (response is Map<String, dynamic> && response.containsKey('result')) {
        final assetTimeDetail = AssetTimeDetail.fromJson(response);
        if (assetTimeDetail.result?.status == 'success' && assetTimeDetail.result?.data != null) {
          final newAssets = assetTimeDetail.result!.data as List<Datum>;

          _assets.addAll(newAssets);

          if (newAssets.length < pageSize) {
            isLastPage = true;
            refreshController.loadNoData();
          } else {
            isLastPage = false;
            currentPage++;
            refreshController.loadComplete();
          }
        } else {
          isLastPage = true;
          refreshController.loadNoData();
          if (isInitialLoad) {
            _assets.clear();
            filteredAssets.clear();
          }
        }
      } else {
        isLastPage = true;
        refreshController.loadNoData();
        if (isInitialLoad) {
          _assets.clear();
          filteredAssets.clear();
        }
      }
      filteredAssets.assignAll(_assets);
      refreshController.refreshCompleted();
    } catch (e) {
      if (isInitialLoad) {
        _assets.clear();
        filteredAssets.clear();
      }
      refreshController.loadFailed();
      refreshController.refreshFailed();
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        'Tải dữ liệu thất bại',
        SnackbarType.error,
      );
    } finally {
      if (isInitialLoad) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMore() async {
    if (isLastPage) {
      refreshController.loadNoData();
      return;
    }
    await fetchAssetUptimeList(isInitialLoad: false);
  }

  Future<void> onRefresh() async {
    await fetchAssetUptimeList(isInitialLoad: true);
  }

  void handleSearch(String query) {
    final trimmedQuery = query.trim();
    if (_searchQuery.value == trimmedQuery) return;

    _searchQuery.value = trimmedQuery;
    fetchAssetUptimeList(isInitialLoad: true);
  }

  void filterByTag(String tag) {
    if (selectedTag.value == tag) return;
    selectedTag.value = tag;
    fetchAssetUptimeList(isInitialLoad: true);
  }
}
