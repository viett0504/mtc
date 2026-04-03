import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ScanQrController extends GetxController {
  final ApiService _apiService = ApiService.call();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isScanned = false.obs;

  Future findAssetByQrCode(String qrCode) async {
    if (isScanned.value) return;

    isScanned.value = true;
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final requestBody = {
        "qr_code": qrCode,
      };

      final response = await _apiService.findAssetByQr(requestBody);

      if (response == null) {
        throw Exception('No data received from API');
      }

      if (response is Map<String, dynamic>) {
        final result = response['result'];

        if (result is Map<String, dynamic>) {
          final status = result['status'];
          final data = result['data'];

          if (status == 'success' && data is Map<String, dynamic>) {
            final assetId = data['id'] ?? data['asset_id'];
            if (assetId != null) {
              Get.offAndToNamed(Routes.assetDetailPage, arguments: {'id': assetId});
              return;
            } else {
              throw Exception('Không tìm thấy asset_id trong dữ liệu.');
            }
          } else if (status == 'error') {
            final message = result['message'] ?? 'Lỗi không xác định từ API';
            throw Exception(message);
          }
        }

        throw Exception('Phản hồi từ API không đúng định dạng.');
      } else {
        throw Exception('Phản hồi từ API không phải dạng Map.');
      }
    } on DioException catch (e) {
      String detailedError = 'Network error';
      if (e.response != null) {
        detailedError = 'Status ${e.response?.statusCode}: ${e.response?.data ?? e.message}';
      } else {
        detailedError = e.message ?? 'Unknown network error';
      }
      errorMessage.value = 'Failed to find asset: $detailedError';
      // Get.snackbar('Error', errorMessage.value);
      EasyLoading.showToast('Error: ${errorMessage.value}', toastPosition: EasyLoadingToastPosition.center);
    } catch (e) {
      errorMessage.value = 'Failed to find asset: $e';
      // Get.snackbar('Error', errorMessage.value);
      EasyLoading.showToast('Error: ${errorMessage.value}', toastPosition: EasyLoadingToastPosition.center);
    } finally {
      isLoading.value = false;
      Future.delayed(const Duration(milliseconds: 2000), () {
        isScanned.value = false;
      });
    }
  }
}
