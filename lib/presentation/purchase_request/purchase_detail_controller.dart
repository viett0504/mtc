import 'package:base_getx/core/models/purchase/purchase_detail_model.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/purchase_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class PurchaseDetailController extends GetxController {
  final _purchaseRepository = PurchaseRepository.call;

  final Rxn<PurchaseRequestDetail> detailModel = Rxn<PurchaseRequestDetail>();
  final RxBool isLoading = true.obs;
  final RxBool enableButton = false.obs;
  final RxString externalCode = ''.obs;

  Future<void> getDetailPurchase(int id) async {
    isLoading.value = true;
    final data = await _purchaseRepository.detailPurchase(id);
    detailModel.value = data;
    checkEnableButton(detailModel.value?.approvers ?? []);
    isLoading.value = false;
  }

  void getExternalCode() {
    var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    externalCode.value = user.externalCode ?? '';
  }

  void checkEnableButton(List<Approver>? approvers) {
    for (var v in (approvers ?? [])) {
      if (v.user?.externalCode == externalCode.value && v.status == 'approved') {
        enableButton.value = true;
        continue;
      }
    }
  }

  Future<void> cancelRequestPurchase(int id, String? reason) async {
    _showLoading();
    final response = await _purchaseRepository.cancelRequest(
      detailModel.value?.id ?? 0,
      reason,
    );
    final result = response?['result'];
    final code = result?['code'];

    if (code == 200) {
      _showSuccess('Hủy thành công');
      await getDetailPurchase(id);
      // Gọi lại API chi tiết hoặc đóng màn hình tùy luồng
    } else {
      _showError(
        'Từ chối thất bại',
      );
    }
  }

  Future<void> rejectRequestPurchase(int id, String? reason) async {
    _showLoading();

    final response = await _purchaseRepository.rejectRequest(
      detailModel.value?.id ?? 0,
      reason,
    );
    final result = response?['result'];
    final code = result?['code'];
    if (code == 200) {
      _showSuccess('Từ chối thành công');
      await getDetailPurchase(id);
      // Gọi lại API chi tiết hoặc đóng màn hình tùy luồng
    } else {
      _showError(
        'Từ chối thất bại',
      );
    }
  }

  Future<void> approveRequestPurchase() async {
    _showLoading();

    final response = await _purchaseRepository.acceptRequest(detailModel.value?.id ?? 0);
    final result = response?['result'];
    final code = result?['code'];
    if (code == 200) {
      _showSuccess('Duyệt thành công');
      await getDetailPurchase(detailModel.value?.id ?? 0);
    } else {
      _showError(
        'Duyệt thất bại',
      );
    }
  }

  String getTimelineTitle(String? html) {
    if (html == null || html.isEmpty) return 'Cập nhật';
    if (html.contains('Đã phê duyệt')) return 'Đơn đã được duyệt';
    if (html.contains('chờ duyệt')) return 'Đơn đang chờ duyệt';
    if (html.contains('được tạo')) return 'Đơn yêu cầu hỗ trợ đã được tạo';
    return 'Cập nhật';
  }

  String formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} '
          '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return dateStr;
    }
  }

  String mapStatus(String? status) {
    switch (status) {
      case 'new':
        return 'Mới';
      case 'approved':
        return 'Đã duyệt';
      case 'refused':
        return 'Từ chối';
      case 'pending':
        return 'Chờ duyệt';
      case 'cancel':
        return 'Đã huỷ';
      default:
        return 'Không xác định';
    }
  }

  void _showLoading() {
    if (!Get.testMode) {
      EasyLoading.show();
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  void _showSuccess(String msg) {
    if (!Get.testMode) EasyLoading.showSuccess(msg);
  }

  void _showError(String msg) {
    if (!Get.testMode) EasyLoading.showError(msg, duration: const Duration(seconds: 3));
  }
}
