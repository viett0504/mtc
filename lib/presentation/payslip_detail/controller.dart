import 'package:base_getx/common/widget/snackbar_utils.dart';
import 'package:base_getx/core/models/payslip/payslip_detail/payslip.dart';
import 'package:base_getx/core/repository/payslip_repo.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class PayslipDetailController extends GetxController {
  static PayslipDetailController get call => Get.find();
  final _payslipRepository = PayslipRepository.call;
  final _dateTime = Rx<DateTime>(DateTime.now());
  DateTime get dateTime => _dateTime.value;
  void setDateTime(DateTime dateTime) => _dateTime.value = dateTime;
  final payslipDetail = Rxn<PayslipDetail>();
  Future<void> getPaySlip(int id, {bool refresh = false}) async {
    _showLoading();
    try {
      final result = await _payslipRepository.getDetailPayslips(id);
      payslipDetail.value = result;
    } catch (e) {
      SnackbarUtils.showError("Không thể lấy phiếu lương");
    } finally {
      _dismissLoading();
    }
  }

  void _showLoading({String? status}) {
    if (!Get.testMode) {
      EasyLoading.show(status: status);
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }
}
