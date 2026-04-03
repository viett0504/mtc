import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class AssetDetailDashboardController extends GetxController {
  final Rx<AssetDetails?> assetDetail = Rx<AssetDetails?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final ApiService _apiService = ApiService.call();
  final int assetId;

  AssetDetailDashboardController(this.assetId);

  @override
  void onInit() {
    super.onInit();
    fetchAssetDetails();
  }

  Future<void> fetchAssetDetails() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.getAssetDetailById(assetId);
      if (response == null) {
        throw Exception('No data received from API');
      }

      if (response is Map<String, dynamic>) {
        if (response.containsKey('status') && response['status'] == 'error') {
          throw Exception(response['message'] ?? 'Unknown error from API');
        }

        final assetResponse = ListAssetDetail.fromJson(response);
        if (assetResponse.data != null) {
          assetDetail.value = assetResponse.data!;
        } else {
          throw Exception('No asset details found in API response');
        }
      } else {
        throw Exception('Invalid API response format');
      }
    } on DioException catch (e) {
      String detailedError = 'Network error';
      if (e.response != null) {
        detailedError = 'Status ${e.response?.statusCode}: ${e.response?.data ?? e.message}';
      } else {
        detailedError = e.message ?? 'Unknown network error';
      }
      errorMessage.value = 'Failed to fetch asset details: $detailedError';
      Get.snackbar('Error', errorMessage.value);
    } catch (e) {
      errorMessage.value = 'Failed to fetch asset details: $e';
      Get.snackbar('Error', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
