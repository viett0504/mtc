import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/repository/inout_repo.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class InOutManagerController extends GetxController {
  static InOutManagerController get call => Get.find<InOutManagerController>();
  final _inOutRepo = InoutRepo.call;

  final _myRequestController = RefreshController();
  RefreshController get myRequestController => _myRequestController;

  final _historyController = RefreshController();
  RefreshController get historyController => _historyController;

  final _myRequests = RxList<MyInOutRequest>();
  List<MyInOutRequest> get myRequests => _myRequests;
  int? _nextRequestPage;

  final _histories = RxList<MyInOutRequest>();
  List<MyInOutRequest> get histories => _histories;
  int? _nextHistoryPage;

  final _stateList = StateList.confirm.obs;
  StateList get stateList => _stateList.value;
  void setStateList(StateList stateList) => _stateList.value = stateList;

  void getMyRequests({bool isRefresh = false, bool isMyRequest = true}) async {
    _showLoading();
    try {
      if (isRefresh) {
        _nextRequestPage = null;
        _myRequests.clear();
      }
      final result = await _inOutRepo.getMyInOutRequest(stateList.state, isMyRequest, page: _nextRequestPage ?? 1);
      _nextRequestPage = result.next;
      _myRequests.addAll(result.result);
      _myRequestController.refreshCompleted();
      _myRequestController.loadComplete();
      if (_nextRequestPage == null) {
        _myRequestController.loadNoData();
      }
    } finally {
      _dismissLoading();
    }
  }

  void getHistories({bool isRefresh = false}) async {
    if (isRefresh) {
      _nextHistoryPage = null;
      _histories.clear();
    }
    final result = await _inOutRepo.getInOutManagerRequest(_stateList.value.state, page: _nextHistoryPage ?? 1);
    _nextHistoryPage = result.next;
    _histories.addAll(result.result);
    _historyController.refreshCompleted();
    _historyController.loadComplete();
    if (_nextHistoryPage == null) {
      _historyController.loadNoData();
    }
  }

  Future<void> refuseRequest(int id, String reason) async {
    _showLoading(mask: true);
    try {
      await _inOutRepo.refuseRequest(id, reason);
    } finally {
      _dismissLoading();
    }
  }

  Future<void> cancelRequestInOut(int id, String reason) async {
    _showLoading(mask: true);
    try {
      await _inOutRepo.cancelRequestInOut(id, reason);
    } finally {
      _dismissLoading();
    }
  }

  // Thay đổi kiểu trả về từ Future<void> thành Future<dynamic>
  Future<ResponseData<dynamic>> approveRequest(int id) async {
    _showLoading(mask: true);
    try {
      return await _inOutRepo.approveRequest(id);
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
}
