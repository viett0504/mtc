import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/models.dart' show UserLogin;
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/payment_request/list_request/list_request_controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/models/payment_request/payment_request_detail_model.dart';
import 'package:base_getx/core/repository/payment_request_repo.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_filex/open_filex.dart';

class PaymentRequestDetailController extends GetxController {
  final PaymentRequestRepository repository;

  final userId = 0.obs;

  PaymentRequestDetailController({required this.repository});

  void setUID() {
    var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    userId.value = user.uid ?? 0;
  }

  var paymentRequestDetail = Rxn<PaymentRequestDetailModel>();
  var isLoading = false.obs;
  var error = RxnString();
  var downloadProgress = <int, double>{}.obs;

  Future<void> fetchPaymentRequestDetail({int? approverId, int? id, int? systemRegistryId}) async {
    isLoading.value = true;
    error.value = null;
    try {
      final result = await repository.fetchDetail(approverId: approverId, id: id, systemRegistryId: systemRegistryId);
      paymentRequestDetail.value = result;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadFileWithProgress(Attachment file) async {
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      status = await Permission.storage.request();
    }

    if (!status.isGranted) {
      _showToast('Không có quyền truy cập bộ nhớ');
      return;
    }

    Directory? directory = await getExternalStorageDirectory();
    if (directory == null) {
      _showToast('Không tìm thấy thư mục lưu trữ');
      return;
    }
    final savePath = "${directory.path}/downloads/${file.name}";

    final dio = Dio();
    final fileId = file.id ?? 0;

    try {
      downloadProgress[fileId] = 0.0;
      await dio.download(
        AppConstants.baseUrl + (file.url ?? ''),
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            downloadProgress[fileId] = received / total;
          }
        },
      );

      _showToast('Tải xuống thành công!\nĐã lưu tại: $savePath');
      OpenFilex.open(savePath);
    } on DioException catch (e) {
      _showToast('Tải xuống thất bại.');
    } finally {
      downloadProgress.remove(fileId);
    }
  }

  Future<void> rejectPaymentApprove(int? id, int? companyId, {String? reason}) async {
    _showLoading();
    try {
      var paymentDetail = paymentRequestDetail.value?.paymentRequestsDetails?.first;
      var response = await repository.actionRefusePayment(
        paymentRequestId: id ?? 0,
        systemRegisterId: paymentDetail?.systemRegistryId ?? 0,
        companyId: companyId ?? 0,
        reason: reason,
      );
      final result = response['result'];
      final status = result?['status']?.toString().toLowerCase();
      if (status == 'success') {
        final message = result?['message'] ?? 'Thành công';
        _showSuccess(message);
        Get.back();
        if (Get.isRegistered<PaymentRequestController>()) {
          await PaymentRequestController.call.init(PaymentRequestController.call.isMyRequest);
        }
      } else {
        final message = result?['message'] ?? 'Đã xảy ra lỗi';
        _showError(message);
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      _dismissLoading();
    }
  }

  Future<void> paymentApprove(
    int? id,
    int idPaymentRequest,
    String? actionName,
    int? companyId, {
    String? reason,
  }) async {
    _showLoading();
    try {
      var paymentDetail = paymentRequestDetail.value?.paymentRequestsDetails?.first;
      final success = await repository.approvePayment(
        paymentRequestId: id ?? 0,
        modelName: paymentDetail?.modelName ?? '',
        actionName: actionName ?? '',
        systemRegistryId: paymentDetail?.systemRegistryId ?? 0,
        companyId: companyId ?? 0,
        reason: reason,
      );
      if (success) {
        _showToast((actionName == 'action_approve') ? 'Phiếu đã được phê duyệt' : 'Phiếu đã hủy duyệt');
        Get.back();
        if (Get.isRegistered<PaymentRequestController>()) {
          await PaymentRequestController.call.init(PaymentRequestController.call.isMyRequest);
        }
      } else {
        _showToast((actionName == 'action_approve') ? 'Không thể phê duyệt phiếu' : 'Không thể hủy duyệt phiếu');
      }
    } catch (e) {
      _showToast(e.toString());
    } finally {
      _dismissLoading();
    }
  }

  void _showLoading({bool mask = false}) {
    if (!Get.testMode) {
      EasyLoading.show(
        maskType: mask ? EasyLoadingMaskType.black : EasyLoadingMaskType.none,
        dismissOnTap: !mask,
      );
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  void _showSuccess(String message) {
    if (!Get.testMode) EasyLoading.showSuccess(message);
  }

  void _showError(String message) {
    if (!Get.testMode) EasyLoading.showError(message);
  }

  void _showToast(String message) {
    if (!Get.testMode) {
      EasyLoading.showToast(message, toastPosition: EasyLoadingToastPosition.center);
    }
  }

  Uint8List? base64ToBytes(String? base64String) {
    if (base64String == null || base64String.isEmpty) return null;
    try {
      return base64Decode(base64String);
    } catch (e) {
      return null;
    }
  }
}
