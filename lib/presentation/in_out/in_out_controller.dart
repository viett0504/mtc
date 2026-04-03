import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/common/widget/error_popup.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/inout_repo.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class InOutController extends GetxController {
  static InOutController get call => Get.find<InOutController>();
  final _inOutRepo = InoutRepo.call;
  final _hourListController = RefreshController();
  final reasonController = TextEditingController();
  Rxn<User> userParentId = Rxn<User>();
  RefreshController get hourListController => _hourListController;

  final _editListController = RefreshController();
  RefreshController get editListController => _editListController;

  final _listInOut = RxList<InOut>();
  List<InOut> get listInOut => _listInOut;
  int? _nextInOutPage;

  final _indexEdit = RxInt(-1);
  int get indexEdit => _indexEdit.value;
  void setIndexEdit(int index) {
    _indexEdit.value = index;
  }

  final List<XFile>? images = [];

  final _stateList = StateList.confirm.obs;
  StateList get stateList => _stateList.value;
  void setStateList(StateList stateList) => _stateList.value = stateList;

  final _listEdit = RxList<InOutRequest>();
  List<InOutRequest> get listEdit => _listEdit;
  int? _nextRequestPage;

  final _startDate = Rx<DateTime>(
    DateTime(DateTime.now().year, DateTime.now().month, 1),
  );
  final Rx<DateTime> _dateTime = Rx<DateTime>(
    DateTime(DateTime.now().year, DateTime.now().month, 1),
  ); // Khởi tạo null
  final Rx<DateTime> _dateTimeUser = Rx<DateTime>(
    DateTime(DateTime.now().year, DateTime.now().month, 1),
  ); // Khởi tạo null

  DateTime get startDate => _startDate.value;
  DateTime get dateTime => _dateTime.value;
  void setDateTimeHour(DateTime date) => _dateTime.value = date;

  void setStartDate(DateTime? date) => _startDate.value = date!.copyWith(hour: 0, minute: 0, second: 0);
  DateTime get dateTimeUser => _dateTimeUser.value; //lấy ngày làm của user gửi lên
  void setDateTimeUser(DateTime date) => _dateTimeUser.value = date;

  final _endDate = Rx<DateTime>(DateTime.now().copyWith(hour: 23, minute: 59, second: 59));
  DateTime get endDate => _endDate.value;
  void setEndDate(DateTime? date) => _endDate.value = date!.copyWith(hour: 23, minute: 59, second: 59);

  Future<void> getInOutList({bool isRefresh = false}) async {
    _showLoading();
    if (isRefresh) {
      _nextInOutPage = null;
      _listInOut.clear();
    }
    final result = await _inOutRepo.getInOutHistories(startDate, endDate, page: _nextInOutPage ?? 1);
    _nextInOutPage = result.next;
    _listInOut.addAll(result.result);
    _hourListController.refreshCompleted();
    _hourListController.loadComplete();
    if (_nextInOutPage == null) {
      _hourListController.loadNoData();
    }
    _dismissLoading();
  }

  Future<void> editInOut(int id, DateTime dateIn, DateTime dateOut, String reason) async {
    _showLoading(mask: true);
    await _inOutRepo.requestEditInOut(id, dateIn.toUtc(), dateOut.toUtc(), reason);
    _showSuccess('Đơn sửa đã được gửi!');
    _indexEdit.value = -1;
    _dismissLoading();
  }

  Future<void> uploadImage(int id) async {
    _showLoading(mask: true);
    await _inOutRepo.uploadImageInOut(images ?? [], id);
    _dismissLoading();
    // EasyLoading.showSuccess('Đơn sửa đã được lưu!');
  }

  Future<void> createInOutEdit({String? type}) async {
    if (reasonController.text.isEmpty) {
      _showErrorDialog('Vui lòng nhập lý do sửa');
      return;
    }
    if ((images ?? []).isEmpty) {
      _showErrorDialog('Vui lòng tải ảnh');
      return;
    }
    _showLoading(status: 'Đang tạo đơn...');

    var data = await _inOutRepo.createInOut(
      reason: reasonController.text,
      date: DateFormatterUtil.formatDate(dateTimeUser, formatter: 'yyyy-MM-dd') ?? '',
      time: DateFormatterUtil.formatDate(dateTime.toUtc()),
      type: type ?? '',
      approveId: userParentId.value?.id ?? 0,
    );
    if (data == null) {
      _dismissLoading();
      _showError('Không thể tạo đơn. Vui lòng thử lại!');
      return;
    }
    final int id = data['result'] ?? 0;
    final messageError = data['error']?['data']?["message"] ?? '';

    if (id == 0) {
      _dismissLoading();
      _showError('Tạo đơn thất bại!\n$messageError');
      return;
    }
    _showLoading(status: 'Đang tải ảnh lên...');
    await uploadImage(id);
    _showLoading(status: 'Đang gửi đơn...');
    await _inOutRepo.actionSend(id);
    _dismissLoading();
    _showCustomSnackBar('Đơn đã được gửi thành công', SnackbarType.success);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!Get.testMode) Get.back();
  }

  @override
  void onClose() {
    _hourListController.dispose();
    _editListController.dispose();
    reasonController.dispose();
    super.onClose();
  }

  void _showLoading({bool mask = false, String? status}) {
    if (!Get.testMode) {
      EasyLoading.show(
        status: status,
        maskType: mask ? EasyLoadingMaskType.black : EasyLoadingMaskType.none,
        dismissOnTap: false,
      );
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  void _showSuccess(String msg) {
    if (!Get.testMode) EasyLoading.showSuccess(msg);
  }

  void _showError(String msg) {
    if (!Get.testMode) EasyLoading.showError(msg);
  }

  void _showErrorDialog(String msg) {
    if (!Get.testMode) showErrorDialog(msg);
  }

  void _showCustomSnackBar(String msg, SnackbarType type) {
    if (!Get.testMode) {
      CustomSnackbar.showCustomSnackBar(Get.context!, msg, type);
    }
  }

  Future<void> getEditList({bool isRefresh = false}) async {
    if (isRefresh) {
      _nextRequestPage = null;
      _listEdit.clear();
    }
    final result = await _inOutRepo.getInOutRequest(stateList.state, page: _nextRequestPage ?? 1);
    _nextRequestPage = result.next;
    _listEdit.addAll(result.result);
    _editListController.refreshCompleted();
    _editListController.loadComplete();
    if (_nextRequestPage == null) {
      _editListController.loadNoData();
    }
  }
}
