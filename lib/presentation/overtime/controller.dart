import 'package:base_getx/common/widget/snackbar_utils.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class OvertimeController extends GetxController {
  static OvertimeController get call {
    if (!Get.isRegistered<OvertimeController>()) {
      Get.put(OvertimeController());
    }
    return Get.find();
  }

  final RefreshController listController = RefreshController();

  TimeKeepingRepo get _timeKeepingRepo => TimeKeepingRepo.call;

  final _listOT = RxList<OverTime>();

  List<OverTime> get listOT => _listOT;
  int? _nextPage;

  final _startDate = Rx<DateTime?>(null);

  DateTime? get startDate => _startDate.value;

  void setStartDate(DateTime? date) => _startDate.value = date;

  final _endDate = Rx<DateTime?>(null);

  DateTime? get endDate => _endDate.value;

  void setEndDate(DateTime? date) => _endDate.value = date;

  final _status = Rx<OTStatus>(OTStatus.all);

  OTStatus get otStatus => _status.value;

  void setStatus(OTStatus status) => _status.value = status;

  final _statusManager = Rx<OTManagerStatus>(OTManagerStatus.all);

  OTManagerStatus get otManagerStatus => _statusManager.value;

  void setManagerStatus(OTManagerStatus status) => _statusManager.value = status;

  final _otDetail = Rx<ApprovalRequest?>(null);

  final otTypeList = <Map<String, dynamic>>[].obs;

  void setFullName() {
    var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    textFullNameController.text = user.name ?? '';
  }

// Giá trị được chọn
  final RxnString selectedOtType = RxnString();

  ApprovalRequest? get otDetail => _otDetail.value;
  final Rxn<User> selectedApprover = Rxn<User>();
  final Rxn<User> selectedApproverv2 = Rxn<User>();
  final textFieldOtController = TextEditingController();
  final textFullNameController = TextEditingController();
  final dateOtController = TextEditingController();
  final startController = TextEditingController();
  final endController = TextEditingController();
  final totalController = TextEditingController();
  final statusController = TextEditingController();
  final reasonController = TextEditingController();

  void setOvertimeDetail(ApprovalRequest? overtime) => _otDetail.value = overtime;

  void disposeDetail() {
    setOvertimeDetail(null);
  }

  void setOtType(String? value) => selectedOtType.value = value;

  String? get otType => selectedOtType.value;

  String? getOtLabel(String otTypeKey) {
    for (var item in otTypeList) {
      if (item['key'] == otTypeKey) {
        return item['label'];
      }
    }
    return null;
  }

  Future<void> getOvertimeDetail(int id) async {
    _showLoading(mask: true);
    final result = await _timeKeepingRepo.getOvertimeDetail(id);
    setOvertimeDetail(result);
    _dismissLoading();
  }

  Future<void> getListOT(bool isMyRequest, {bool isRefresh = false}) async {
    if (isRefresh) {
      _nextPage = null;
      _listOT.clear();
    }
    _showLoading(mask: true);
    final result = await (isMyRequest
        ? _timeKeepingRepo.getOverTime(
            startDate,
            endDate,
            otStatus,
            page: _nextPage ?? 1,
          )
        : otManagerStatus == OTManagerStatus.pending
            ? _timeKeepingRepo.getManagerApproveOT(
                startDate,
                endDate,
                otManagerStatus,
                page: _nextPage ?? 1,
              )
            : _timeKeepingRepo.getManagerHistoryApprovedOT(
                startDate,
                endDate,
                otManagerStatus,
                page: _nextPage ?? 1,
              ));
    _nextPage = result.next;
    _listOT.addAll(result.result);
    _dismissLoading();
    listController.refreshCompleted();
    listController.loadComplete();
    if (_nextPage == null) {
      listController.loadNoData();
    }
  }

  Future<bool> createOT(
    DateTime otDate,
    double startTime,
    double endTime,
    String reason,
  ) async {
    _showLoading(mask: true);
    final result = await _timeKeepingRepo.createOT(
      otDate,
      startTime,
      endTime,
      reason,
      textFieldOtController.text.toString(),
      selectedApprover.value!,
      selectedApproverv2.value!,
      selectedOtType.value ?? '',
    );
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> approveOT() async {
    _showLoading(mask: true);
    final result = await _timeKeepingRepo.approveOT(
      otDetail?.id ?? -1,
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> refuseOT(String reason) async {
    _showLoading(mask: true);
    final result = await _timeKeepingRepo.refuseOT(
      otDetail?.id ?? -1,
      reason,
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> cancelOT(String reason) async {
    _showLoading(mask: true);
    final result = await _timeKeepingRepo.cancelOT(
      otDetail?.id ?? -1,
      reason,
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  bool canApprove(int index, List<RequestApprovalUser> list) {
    if (index == 0) return true; // cấp đầu tiên luôn được duyệt

    for (int i = 0; i < index; i++) {
      final state = list[i].state?.toLowerCase() ?? '';
      if (state != OTManagerStatus.pending.key) {
        return false; // nếu cấp trước chưa duyệt thì không cho duyệt cấp hiện tại
      }
    }
    return true;
  }

  bool get isVisibleBottomButton {
    // Nếu leaveDetail chưa load thì không hiển thị nút
    var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);

    if (otDetail == null) return false;
    bool stateManager = false;
    bool stateEmployee = false;
    stateEmployee = otDetail?.employeeId?.id.toString() == user.employeeId.toString();
    final list = otDetail?.requestApprovalUserLineIds ?? [];

    for (int i = 0; i < list.length; i++) {
      final e = list[i];

      if (e.userId?.id == user.uid) {
        final isPendingOrConfirm = e.state == OTManagerStatus.pending.key || e.state == OTStatus.confirm.key;

        if (isPendingOrConfirm) {
          stateManager = true;
        }
      }
    }

    final state = otDetail!.state;
    bool? isNextApproverId = otDetail?.nextApproverId == user.uid;
    final statusEnum = OTStatus.fromString(state);

    final isFinalized =
        statusEnum == OTStatus.cancel || statusEnum == OTStatus.refuse || statusEnum == OTStatus.validate;

    if (stateEmployee && !isFinalized) return stateEmployee;

    return !isFinalized && stateManager && isNextApproverId;
  }

  //Lấy danh sách loại OT

  Future<void> loadLeaveTypes() async {
    try {
      // Gọi API lấy danh sách
      final List<LeaveTypeModel> data = await TimeKeepingRepo.call.fetchLeaveTypes();
      if (data.isNotEmpty) {
        otTypeList.value = data.map((item) {
          return {
            'key': item.id.toString(),
            'label': item.name,
          };
        }).toList();
      }
    } catch (e) {
      SnackbarUtils.showError(e.toString());
    } finally {
      //   isLoading.value = false;
    }
  }

  @override
  void onClose() {
    listController.dispose();
    textFieldOtController.dispose();
    textFullNameController.dispose();
    dateOtController.dispose();
    startController.dispose();
    endController.dispose();
    totalController.dispose();
    statusController.dispose();
    reasonController.dispose();
    super.onClose();
  }

  void _showLoading({bool mask = false}) {
    if (!Get.testMode) {
      EasyLoading.show(
        maskType: mask ? EasyLoadingMaskType.black : EasyLoadingMaskType.none,
        dismissOnTap: false,
      );
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  void _showError(String msg) {
    if (!Get.testMode) EasyLoading.showError(msg);
  }
}
