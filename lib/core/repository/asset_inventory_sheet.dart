import 'package:base_getx/common/utils/app_handler.dart';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/inventory/asset_inventory_line.dart';
import 'package:base_getx/core/models/inventory/asset_inventory_sheet.dart';
import 'package:base_getx/core/models/inventory/asset_scan_qr_updates.dart';
import 'package:base_getx/core/models/inventory/asset_update_status_response.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/controller/inventory_detail_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AssetInventorySheetRepository {
  static AssetInventorySheetRepository get call => Injection.locator<AssetInventorySheetRepository>();

  Future<AssetInventorySheetResponse> getAssetInventorySheets({
    String? startDate,
    String? endDate,
    String? state,
    int page = 1,
    int pageSize = 20,
  }) async {
    final body = {
      "filters": {
        if (startDate != null) "start_date": startDate,
        if (endDate != null) "end_date": endDate,
        if (state != null && state.isNotEmpty) "state": state,
        "page": page,
        "page_size": pageSize,
      },
    };
    return _executeRequest(
      () => ApiService.call().getAssetInventorySheets(body),
      (response) => AssetInventorySheetResponse.fromJson(response),
      'Lỗi khi lấy danh sách phiếu kiểm kê',
    );
  }

  Future<AssetInventorySheetDetailResponse> getInventorySheetDetail(int id) async {
    return _executeRequest(
      () => ApiService.call().getAssetInventorySheetDetail(id, {}),
      (response) => AssetInventorySheetDetailResponse.fromJson(response),
      'Lỗi khi lấy chi tiết phiếu kiểm kê',
    );
  }

  Future<AssetInventoryLineResponse> getInventoryListLine(int id) async {
    return _executeRequest(
      () => ApiService.call().getAssetInventoryListLine(id, {}),
      (response) => AssetInventoryLineResponse.fromJson(response),
      'Lỗi khi lấy tài sản kiểm kê',
    );
  }

  Future<AssetScanQrData> scanAssetQrCode(int inventoryId, String assetCode) async {
    return _executeRequest(
      () => ApiService.call().scanAssetQrCode(inventoryId, {'asset_code': assetCode}),
      (response) => AssetScanQrData.fromJson(response['data']),
      'Lỗi khi quét mã QR',
    );
  }

  Future<AssetUpdateStatusData> updateAssetStatus(
    int inventoryLineId,
    Map<String, dynamic> body,
  ) async {
    return _executeRequest(
      () => ApiService.call().updateAssetStatus(inventoryLineId, body),
      (response) => AssetUpdateStatusData.fromJson(response['data']),
      'Không thể cập nhật tình trạng tài sản',
    );
  }

  Future<dynamic> approveAssetInventory(int inventoryId) async {
    try {
      final body = <String, dynamic>{};

      return _executeRequest(
            () => ApiService.call().approveAssetInventory(inventoryId, body),
            (response) => AssetUpdateStatusData.fromJson(response['data']),
        'Có lỗi khi duyệt phiếu',
      );

    } catch (e) {
      throw _handleException(e);
    }
  }
  Future<dynamic> rejectAssetInventory(int inventoryId, String reason) async {
    try {
      final body = {
        'reason' : reason
      };

      return _executeRequest(
            () => ApiService.call().approveAssetInventory(inventoryId, body),
            (response) => AssetUpdateStatusData.fromJson(response['data']),
        'Có lỗi xảy ra',
      );

    } catch (e) {
      throw _handleException(e);
    }
  }
  Future<dynamic> submitAssetInventory(int inventoryId) async {
    try {
      final body = <String, dynamic>{};

      return _executeRequest(
            () => ApiService.call().approveAssetInventory(inventoryId, body),
            (response) => AssetUpdateStatusData.fromJson(response['data']),
        'Có lỗi khi gửi duyệt',
      );

    } catch (e) {
      throw _handleException(e);
    }
  }


  Exception _handleException(dynamic error) {
    if (error is Exception) {
      return error;
    }
    return Exception(error?.toString() ?? 'Unknown error');
  }

  Future<T> _executeRequest<T>(
      Future<dynamic> Function() apiCall,
      T Function(dynamic) parser,
      String errorMessage,
      ) async {
    try {
      final response = await apiCall();

      if (response?['error']?['message'] == "Odoo Server Error") {
        EasyLoading.showInfo('Phiên đăng nhập đã hết hạn');
        UserRepository.call.setLoginState(false);
        AppHandler.handleUnauthorized();
        throw Exception(response['error']['message'] ?? errorMessage);
      }

      if (response['result']?['status'] == "error") {
        throw Exception(response['result']['message'] ?? errorMessage);
      }

      return parser(response['result']);
    } catch (e) {
      throw (e is Exception) ? e : Exception('Đã xảy ra lỗi: $e');
    }
  }


}
