import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/core/models/business/business_v2/detail_business_model.dart';
import 'package:base_getx/core/repository/business_repo.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class BusinessController extends GetxController {
  static BusinessController get call {
    if (!Get.isRegistered<BusinessController>()) {
      Get.put(BusinessController());
    }
    return Get.find();
  }

  final _listController = RefreshController();

  RefreshController get listController => _listController;

  BusinessRepository get _businessRepo => BusinessRepository.call;

  final _missionType = Rx<MissionType>(MissionType.training);

  MissionType get missionType => _missionType.value;

  final _startDate = Rx<DateTime?>(null);

  DateTime? get startDate => _startDate.value;

  void setStartDate(DateTime date) => _startDate.value = date;

  final _endDate = Rx<DateTime?>(null);

  DateTime? get endDate => _endDate.value;

  void setEndDate(DateTime date) => _endDate.value = date;

  void setMissionType(MissionType missionType) => _missionType.value = missionType;

  final _businessList = RxList<BusinessModel>();

  List<BusinessModel> get businessList => _businessList;

  int _page = 1;
  final int _pageSize = 10;
  bool _hasMore = true;

  int? _nextPage; // bạn có thể dùng cái này để lưu trang kế tiếp nếu API trả về

  final Rx<BusinessType> _typeList = Rx<BusinessType>(BusinessType.all);

  BusinessType get typeList => _typeList.value;

  void setTypeList(BusinessType typeList) => _typeList.value = typeList;

  final Rx<BusinessManagerType> _typeManagerList = Rx<BusinessManagerType>(BusinessManagerType.all);

  BusinessManagerType get typeManagerList => _typeManagerList.value;

  void setTypeManagerList(BusinessManagerType typeList) => _typeManagerList.value = typeList;

  final Rx<LeaveDetailData?> _businessDetail = Rx<LeaveDetailData?>(null);

  LeaveDetailData? get businessDetail => _businessDetail.value;

  Rx<LeaveDetailData?> get businessDetailObs => _businessDetail;

  void setBusinessDetail(LeaveDetailData? business) => _businessDetail.value = business;

  void disposeDetail() => setBusinessDetail(null);

  String calculateTime(DateTime? startDate, DateTime? endDate) {
    if (endDate != null && startDate != null) {
      int days = endDate.difference(startDate).inDays;
      if (days >= 0) days += 1;
      if (days <= 1) {
        Duration diff = endDate.difference(startDate);
        if (diff.inHours < 1) {
          return '${diff.inMinutes} phút';
        }
        return '${diff.inHours}h ${diff.inMinutes % 60} phút';
      }
      return '$days ngày';
    }
    return '';
  }

  void getBusinessList(
    bool isMyRequest, {
    bool isRefresh = false,
    bool isWorkFromHome = false,
  }) async {
    if (isRefresh) {
      _page = 1;
      _businessList.clear();
      _hasMore = true;
      _nextPage = null;
    } else {
      if (!_hasMore) {
        listController.loadNoData();
        return;
      }
    }

    if (!Get.testMode) EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);

    final startDate = _startDate.value != null ? DateFormat('yyyy-MM-dd').format(_startDate.value!) : null;
    final endDate = _endDate.value != null ? DateFormat('yyyy-MM-dd').format(_endDate.value!) : null;

    final result = isMyRequest
        ? await _businessRepo.getMyBusinessTripRequests(
            typeList,
            startDate: startDate,
            endDate: endDate,
            isWorkFromHome: isWorkFromHome,
            page: _page,
            size: _pageSize,
          )
        : await _businessRepo.getBusinessRequests(
            typeManagerList,
            startDate: startDate,
            endDate: endDate,
            isWorkFromHome: isWorkFromHome,
            page: _page,
            size: _pageSize,
          );

    if (!Get.testMode) EasyLoading.dismiss();

    _businessList.addAll(result.results);

    // Load refresh hoặc thêm xong
    if (isRefresh) {
      listController.refreshCompleted();
    } else {
      listController.loadComplete();
    }

    // Kiểm tra nếu hết dữ liệu
    final isEnd = result.results.length < _pageSize;
    if (isEnd) {
      _hasMore = false;
      listController.loadNoData();
    } else {
      _page++;
    }
  }

  //xoas down da tao
  Future<bool> deleteBusiness() async {
    if (!Get.testMode) EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    final result = await _businessRepo.deleteBusiness(businessDetail?.id ?? -1);
    if (!Get.testMode) EasyLoading.dismiss();
    if (result.error != null) {
      if (!Get.testMode) EasyLoading.showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<void> getBusinessDetail(int id) async {
    if (!Get.testMode) EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    final result = await _businessRepo.getBusinessDetail(id);
    setBusinessDetail(result.data);
    if (!Get.testMode) EasyLoading.dismiss();
  }

  Future<bool> approveBusiness() async {
    if (!Get.testMode) EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    final result = await _businessRepo.approveBusiness(businessDetail?.id ?? -1);
    if (!Get.testMode) EasyLoading.dismiss();
    if (result.error != null) {
      if (!Get.testMode) EasyLoading.showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  bool get isVisibleBottomButton {
    // Nếu leaveDetail chưa load thì không hiển thị nút
    if (businessDetail == null) return false;

    final state = businessDetail!.state;
    return !(state == BusinessType.cancel.key ||
        state == BusinessType.refuse.key ||
        state == BusinessType.validate.key);
  }

  Future<bool> refuseBusiness(String reason) async {
    if (!Get.testMode) EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    final result = await _businessRepo.refuseBusiness(businessDetail?.id ?? -1, reason);
    if (!Get.testMode) EasyLoading.dismiss();
    if (result.error != null) {
      if (!Get.testMode) EasyLoading.showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> cancelBusiness(String reason) async {
    if (!Get.testMode) EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    final result = await _businessRepo.cancelBusiness(businessDetail?.id ?? -1, reason);
    if (!Get.testMode) EasyLoading.dismiss();
    if (result.error != null) {
      if (!Get.testMode) EasyLoading.showError(result.error!.data?.message ?? '');
      return false;
    }
    return true;
  }

//v2
}

enum MissionType {
  training('Đào tạo'),
  other('Khác');

  final String title;

  const MissionType(this.title);
}
