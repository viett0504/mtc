import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/models/product_purchase_model/product_purchase_detail_model.dart';
import 'package:base_getx/core/repository/product_parchase_repo.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ProductPurchaseDetailController extends GetxController {
  final _purchaseRepository = ProductPurchaseRepository.call;

  final Rxn<ProductPurchaseRequestDetail> detailModel = Rxn<ProductPurchaseRequestDetail>();
  final RxBool isLoading = true.obs;
  final RxBool enableButton = false.obs;
  final RxString externalCode = ''.obs;
  final int purchaseId;

  ProductPurchaseDetailController(this.purchaseId);


  @override
  void onInit() {
    super.onInit();
    getExternalCode();
    getDetailPurchase();
  }


  void getExternalCode(){
    var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    externalCode.value = user.externalCode??'';
  }


  void checkEnableButton(List<Approver>? approvers) {
    for (var v in (approvers ?? [])) {
      if (v.user?.externalCode == externalCode.value &&
          v.status == 'approved') {
        enableButton.value = true;
        continue;
      }
    }
  }

  Future<void> getDetailPurchase() async {
    isLoading.value = true;
    try {
      final data = await _purchaseRepository.detailPurchase(purchaseId);
      detailModel.value = data;
      checkEnableButton(detailModel.value?.approvers ?? []);
    } catch (e) {
      _showError('Tải dữ liệu thất bại: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void cancelRequestPurchase(String? reason) async {
    _showLoading();
    try {
      final response = await _purchaseRepository.cancelRequest(
          detailModel.value?.id ?? 0, reason);
      final result = response?['result'];
      final code = result?['code'];

      if (code == 200) {
        _showSuccess('Hủy thành công');
        await getDetailPurchase();
      } else {
        _showError(result?['message'] ?? 'Hủy thất bại');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      _dismissLoading();
    }
  }

  void rejectRequestPurchase(String? reason) async {
    _showLoading();
    try {
      final response = await _purchaseRepository.rejectRequest(
          detailModel.value?.id ?? 0, reason);
      final result = response?['result'];
      final code = result?['code'];
      if (code == 200) {
        _showSuccess('Từ chối thành công');
        await getDetailPurchase();
      } else {
        _showError(result?['message'] ?? 'Từ chối thất bại');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      _dismissLoading();
    }
  }

  void approveRequestPurchase() async {
    _showLoading();
    try {
      final response =
      await _purchaseRepository.acceptRequest(detailModel.value?.id ?? 0);
      final result = response?['result'];
      final code = result?['code'];
      if (code == 200) {
        _showSuccess('Duyệt thành công');
        await getDetailPurchase();
      } else {
        _showError(result?['message'] ?? 'Duyệt thất bại');
      }
    } catch (e) {
      _showError(e.toString());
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
    if (!Get.testMode) {
      EasyLoading.showError(message, duration: const Duration(seconds: 3));
    }
  }

  // ignore: unused_element
  void _showToast(String message) {
    if (!Get.testMode) {
      EasyLoading.showToast(message, toastPosition: EasyLoadingToastPosition.center);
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
      return
        // '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} '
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
}