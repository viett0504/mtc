import 'package:base_getx/core/models/approver/approver_model.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/leave_balance/leave_balance_model.dart';
import 'package:base_getx/core/models/leave_type/dropdown_option.dart';
import 'package:base_getx/core/models/leave_type/leave_type.dart' as leave_type;
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class LeaveRequestController extends GetxController {
  static LeaveRequestController get call {
    if (!Get.isRegistered<LeaveRequestController>()) {
      Get.put(LeaveRequestController());
    }
    return Get.find();
  }

  final _leaveRequestRepo = LeaveRequestRepo.call;

  final _selectedStartDate = Rx<DateTime?>(null);

  DateTime? get selectedStartDate => _selectedStartDate.value;

  void setSelectedStartDate(DateTime date) => _selectedStartDate.value = date;
  final _selectedEndDate = Rx<DateTime?>(null);

  DateTime? get selectedEndDate => _selectedEndDate.value;

  void setSelectedEndDate(DateTime date) => _selectedEndDate.value = date;

  final _stateList = LeaveState.total.obs;

  LeaveState get stateList => _stateList.value;

  final _stateManagerList = ManagerLeaveState.total.obs;

  ManagerLeaveState get stateManagerList => _stateManagerList.value;
  final Rx<DropdownOption?> selectedOption = Rx<DropdownOption?>(null);

  final RxList<DropdownOption> options = <DropdownOption>[].obs;

  void setStateList(LeaveState stateList) => _stateList.value = stateList;

  void setStateManagerList(ManagerLeaveState stateMnList) => _stateManagerList.value = stateMnList;

  final _leaveDate = RxList<Leave>();

  List<Leave> get leaveDate => _leaveDate;

  final _typeList = RxList<leave_type.LeaveType>();

  List<leave_type.LeaveType> get typeList => _typeList;
  int? _nextRequestPage;

  final Rx<leave_type.LeaveType?> _leaveType = Rx<leave_type.LeaveType?>(null);

  leave_type.LeaveType? get leaveType => _leaveType.value;

  void setTypeList(leave_type.LeaveType? leaveType) => _leaveType.value = leaveType;

  final _startDate = Rx<DateTime?>(null);

  DateTime? get startDate => _startDate.value;

  void setStartDate(DateTime? date) => _startDate.value = date;

  final _endDate = Rx<DateTime?>(null);

  DateTime? get endDate => _endDate.value;

  void setEndDate(DateTime? date) => _endDate.value = date;
  TextEditingController reasonController = TextEditingController();

  final _leaveListController = RefreshController();

  RefreshController get leaveListController => _leaveListController;
  RxBool isEnabled = false.obs;

  final _leaveDetail = Rx<LeaveDetail?>(null);

  LeaveDetail? get leaveDetail => _leaveDetail.value;

  void setLeaveDetail(LeaveDetail? leave) => _leaveDetail.value = leave;

  RxString refuseReason = ''.obs;
  var listApprovers = <ApproverIds>[].obs;
  var selectedApprovers = <UserId?>[].obs;

  var timeDisplays = ''.obs;
  var durationTime = ''.obs;

  bool get isLeaveTypeEnabled => startDate != null;

  Color get leaveTypeBackgroundColor {
    return isLeaveTypeEnabled ? Colors.white : const Color(0xFFF5F5F5);
  }

  Color get leaveTypeTextColor {
    return isLeaveTypeEnabled ? Colors.black : const Color(0xFF9F9F9F);
  }

  Color get leaveTypeIconColor {
    return isLeaveTypeEnabled ? Colors.black : const Color(0xFF9F9F9F);
  }

  Rx<LeaveBalance> lb = LeaveBalance(
    sumAllocationLastYear: 0,
    sumAllocation: 0,
    sumLeave: 0,
    currentExist: 0,
    sumPriorCompensationLastYear: 0,
    totalCompensationDays: 0,
    usedCompensationDays: 0,
    remainingCompensationDays: 0,
  ).obs;

  void updateSelectedApprover(int index, UserId user) {
    if (index >= 0 && index < selectedApprovers.length) {
      selectedApprovers[index] = user;
      updateButtonState();
    }
  }

  UserId? getOrSetDefaultApprover({
    required int index,
    required List<UserId> userOptions,
    required UserId? expectedDefault,
  }) {
    final selectedApprovers = this.selectedApprovers;

    // Nếu danh sách chưa đủ index → add vào
    if (selectedApprovers.length <= index) {
      final defaultUser = userOptions.firstWhereOrNull(
        (u) => u.id == expectedDefault?.id,
      );
      selectedApprovers.add(defaultUser);
      return defaultUser;
    }

    // Nếu đã có nhưng là null → set default
    if (selectedApprovers[index] == null) {
      final defaultUser = userOptions.firstWhereOrNull(
        (u) => u.id == expectedDefault?.id,
      );
      selectedApprovers[index] = defaultUser;
      return defaultUser;
    }

    // Nếu đã có user hợp lệ
    return selectedApprovers[index];
  }

  List<List<dynamic>> buildSelectedApprovers(List<UserId?> selectedApprovers) {
    return selectedApprovers.map((user) {
      final userMap = (user != null && user.id != null && user.id != 0) ? {"user_id": user.id} : {};

      return [0, 0, userMap];
    }).toList();
  }

  void loadApprovers(List<ApproverIds> approvers) {
    listApprovers.value = approvers;
    selectedApprovers.value = List<UserId?>.filled(approvers.length, null);
  }

  //cập nhật trạng thái nghỉ
  void updateStateLeave(bool? isMyRequest) {
    if (isMyRequest ?? true) {
      options.assignAll(
        LeaveState.values.map((e) => DropdownOption(title: e.title, value: e)).toList(),
      );
      // 👇 Gán giá trị mặc định chọn đầu tiên
      selectedOption.value = options.isNotEmpty ? options.first : null;
    } else {
      options.assignAll(
        ManagerLeaveState.values.map((e) => DropdownOption(title: e.title, value: e)).toList(),
      );
      selectedOption.value = options.isNotEmpty ? options.first : null;
    }
  }

  void updateButtonState() {
    isEnabled.value = _leaveType.value != null &&
        _startDate.value != null &&
        _endDate.value != null &&
        isAllApproversSelected() &&
        reasonController.text.isNotEmpty;
  }

  bool isAllApproversSelected() {
    return selectedApprovers.isNotEmpty &&
        selectedApprovers.every((user) => user != null && user.id != null && user.id != 0);
  }

  String calculateTime(DateTime? start, DateTime? end) {
    if (end != null && start != null) {
      Duration difference = end.difference(start);
      if (difference.inHours < 1) {
        return '${difference.inMinutes} phút';
      }
      if (difference.inHours > 24) {
        return '${difference.inDays} ngày';
      }
      return '${difference.inHours}h ${difference.inMinutes % 60} phút';
    }
    return '';
  }

  void disposeCreate() {
    selectedApprovers.value = [];
    listApprovers.value = []; // ← nếu là RxList, gán rỗng
    reasonController.dispose();
    isEnabled.value = false;
    setTypeList(null);
    setStartDate(null);
    setEndDate(null);
    timeDisplays.value = '';
  }

  void disposeDetail() {
    setLeaveDetail(null);
  }

  Future<void> getLeaveBalance() async {
    final LeaveBalanceModel result = await _leaveRequestRepo.getLeaveBalance();
    if (result.result?.leaveBalance != null) {
      lb.value = result.result!.leaveBalance!;
    }
  }

  void clearApprovers() {
    listApprovers.clear();
    selectedApprovers.value = [];
    timeDisplays.value = '';
    setTypeList(null);
    _typeList.clear();
    updateButtonState();
  }

  Future<void> getLeaveType() async {
    clearApprovers();
    _showLoading(mask: true);
    final result = await _leaveRequestRepo.getLeaveType(startDate.toString());
    _typeList.addAll(result.result);
    _dismissLoading();
  }

  Future<void> getLeaveDetail(int id) async {
    _showLoading(mask: true);
    final result = await _leaveRequestRepo.getLeaveDetail(id);
    if (result.stateList == LeaveState.refuse) {
      refuseReason.value = result.approverIds
              ?.firstWhere(
                (approver) => approver.state == "reject",
                orElse: () => ApproverId(),
              )
              .reason ??
          '';
    }
    durationTime.value = result.durationDisplay ?? '';
    setLeaveDetail(result);
    _dismissLoading();
  }

  void checkGetApprover() {
    if (_startDate.value != null && _endDate.value != null && _leaveType.value != null) {
      getApprover();
    }
  }

  Future<void> getApprover() async {
    _showLoading(mask: true);
    try {
      final response = await _leaveRequestRepo.getApprover(
        leaveType!.id,
        startDate!,
        endDate!,
      );
      if (response.result != null) {
        final ApproverModel approver = ApproverModel.fromJson(response.result);
        final List<ApproverIds>? approvers = approver.approverIds;
        // Chi lay nguoi duyet
        final pendingApprovers = approvers?.where((e) => e.state == 'pending').toList();

        loadApprovers(pendingApprovers ?? []);
        timeDisplays.value = approver.timeDisplays ?? '';
      } else {
        listApprovers.clear();
        selectedApprovers.value = [];
        timeDisplays.value = '';
        updateButtonState();
        _showToast(
          '${response.error?.data?.message}',
        );
      }
    } catch (e) {
      listApprovers.clear();
      selectedApprovers.value = [];
      timeDisplays.value = '';
      updateButtonState();
      _showToast(
        'Có lỗi xảy ra, vui lòng kiểm tra lại thời gian, hoặc liên hệ hỗ trợ',
      );
    }
    _dismissLoading();
  }

  Future<bool> createLeaveRequest() async {
    _showLoading(mask: true);
    final result = await _leaveRequestRepo.createLeaveRequest(
      leaveType!.id,
      startDate!,
      endDate!,
      reasonController.text,
      buildSelectedApprovers(selectedApprovers),
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> approveLeave() async {
    _showLoading(mask: true);
    final result = await _leaveRequestRepo.approveLeave(
      leaveDetail?.id ?? -1,
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> refuseLeave(String reason) async {
    _showLoading(mask: true);
    final result = await _leaveRequestRepo.refuseLeave(
      leaveDetail?.id ?? -1,
      reason,
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> cancelLeave(String reason) async {
    _showLoading(mask: true);
    final result = await _leaveRequestRepo.cancelLeave(
      leaveDetail?.id ?? -1,
      reason,
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> deleteLeave() async {
    _showLoading(mask: true);
    final result = await _leaveRequestRepo.deleteLeave(
      leaveDetail?.id ?? -1,
    );
    _dismissLoading();
    if (result.error != null) {
      _showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  bool get isVisibleBottomButton {
    if (leaveDetail == null) return false;
    final state = leaveDetail!.stateList;
    return !(state == LeaveState.cancel || state == LeaveState.refuse || state == LeaveState.validate);
  }

  Future<void> getLeaveList(
    bool isMyRequest, {
    bool isRefresh = false,
  }) async {
    if (isRefresh) {
      _nextRequestPage = null;
      _leaveDate.clear();
    }
    _showLoading(mask: true);
    final result = await (isMyRequest
        ? _leaveRequestRepo.getLeaveList(
            selectedStartDate,
            selectedEndDate,
            stateList,
            page: _nextRequestPage ?? 1,
          )
        : _leaveRequestRepo.getNeedApprovedLeave(
            selectedStartDate,
            selectedEndDate,
            isMyRequest,
            stateManagerList,
            page: _nextRequestPage ?? 1,
          ));
    _nextRequestPage = result.next;
    _leaveDate.addAll(result.result);
    leaveListController.refreshCompleted();
    leaveListController.loadComplete();
    if (_nextRequestPage == null) {
      leaveListController.loadNoData();
    }
    _dismissLoading();
  }

  @override
  void onClose() {
    reasonController.dispose();
    _leaveListController.dispose();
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

  void _showToast(String msg) {
    if (!Get.testMode) {
      EasyLoading.showToast(
        msg,
        duration: const Duration(seconds: 3),
        toastPosition: EasyLoadingToastPosition.center,
      );
    }
  }
}
