import 'package:base_getx/core/models/proposed_shift/proposed_shift_detail_model.dart';
import 'package:base_getx/core/models/proposed_shift/proposed_shift_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ChangeShiftStatus {
  final String key;
  final String value;

  ChangeShiftStatus({required this.key, required this.value});
}

class ChangeShiftsController extends GetxController {
  static ChangeShiftsController get call {
    if (!Get.isRegistered<ChangeShiftsController>()) {
      Get.put(ChangeShiftsController());
    }
    return Get.find();
  }

  final RefreshController listController = RefreshController();
  final ApiService _apiService = ApiService.call();

  final _listShifts = RxList<ProposedShift>();
  final _listShiftOptionModel = RxList<ShiftOptionModel>();

  List<ProposedShift> get listShifts => _listShifts;

  List<ShiftOptionModel> get listShiftOptionModel => _listShiftOptionModel;

  final _shiftDetail = Rx<ProposedShiftDetail?>(null);

  ProposedShiftDetail? get shiftDetail => _shiftDetail.value;

  final statusList = [
    ChangeShiftStatus(key: '', value: 'Tất cả'),
    // ChangeShift_Status(key: 'draft', value: 'Dự thảo'),
    ChangeShiftStatus(key: 'confirm', value: 'Chờ duyệt'),
    ChangeShiftStatus(key: 'validate', value: 'Được phê duyệt'),
    ChangeShiftStatus(key: 'done', value: 'Hoàn thành'),
    ChangeShiftStatus(key: 'refuse', value: 'Bị từ chối'),
    ChangeShiftStatus(key: 'cancel', value: 'Đã hủy'),
  ];

  final _startDate = Rx<DateTime?>(DateTime.now().subtract(const Duration(days: 30)));

  DateTime? get startDate => _startDate.value;

  void setStartDate(DateTime? date) => _startDate.value = date;

  final _endDate = Rx<DateTime?>(DateTime.now());

  DateTime? get endDate => _endDate.value;

  void setEndDate(DateTime? date) => _endDate.value = date;

  final _selectedStatus = Rx<ChangeShiftStatus?>(null);

  ChangeShiftStatus get selectedStatus => _selectedStatus.value ?? statusList.first;

  void setSelectedStatus(ChangeShiftStatus status) {
    _selectedStatus.value = status;
  }

  @override
  void onInit() {
    _selectedStatus.value = statusList.first;
    super.onInit();
  }

  void clearDetail() {
    _shiftDetail.value = null;
  }

  Future<void> getProposedShifts(
    String userIs, {
    bool isRefresh = false,
  }) async {
    if (isRefresh) {
      _listShifts.clear();
    }
    if (EasyLoading.instance.w != null) {
      EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    }

    try {
      final fromDate = startDate != null ? DateFormat('yyyy-MM-dd').format(startDate!) : '';
      final toDate = endDate != null ? DateFormat('yyyy-MM-dd').format(endDate!) : '';

      final dynamic responseData = await _apiService.getProposedShifts(
        userIs,
        fromDate,
        toDate,
        selectedStatus.key,
      );

      final List<ProposedShift> lst = (responseData['data'] as List)
          .where((e) => e != null && e is Map<String, dynamic>)
          .map((e) => ProposedShift.fromJson(e))
          .toList();
      final List<ShiftOptionModel> lstSlot = (responseData['type']['slot_change_id_result'] as List)
          .where((e) => e != null && e is Map<String, dynamic>)
          .map((e) => ShiftOptionModel.fromJson(e))
          .toList();
      _listShifts.addAll(lst);
      _listShiftOptionModel.clear();
      _listShiftOptionModel.addAll(lstSlot);
    } catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError('Lỗi tải dữ liệu: ${e.toString()}');
      }
    } finally {
      listController.refreshCompleted();
      listController.loadComplete();
      if (_listShifts.isEmpty) {
        listController.loadNoData();
      }
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<void> getProposedShiftDetail(int id) async {
    if (EasyLoading.instance.w != null) {
      EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    }
    try {
      final result = await _apiService.getProposedShiftDetail(id);
      if (result.isNotEmpty) {
        _shiftDetail.value = result.first;
      }
    } catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError('Lỗi tải chi tiết: ${e.toString()}');
      }
    } finally {
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<void> approveShift(int id) async {
    if (EasyLoading.instance.w != null) {
      EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    }
    try {
      final dynamic response = await _apiService.approveShift(id, {});

      if (response is Map<String, dynamic> && response.containsKey('result')) {
        final result = response['result'];
        if (result['status'] == 'error') {
          final errorMessage = result['message'] ?? 'Lỗi không xác định từ máy chủ.';
          if (EasyLoading.instance.w != null) {
            EasyLoading.showError(errorMessage);
          }
          throw Exception(errorMessage);
        }
      }
      await getProposedShiftDetail(id);
      Get.back(result: true);
      if (EasyLoading.instance.w != null) {
        EasyLoading.showSuccess('Phê duyệt thành công!');
      }
    } catch (e) {
      if (EasyLoading.instance.w != null && !EasyLoading.isShow) {
        EasyLoading.showError('Phê duyệt thất bại: ${e.toString()}');
      }
    } finally {
      if (EasyLoading.instance.w != null && EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<void> refuseShift(int id, String reason) async {
    if (EasyLoading.instance.w != null) {
      EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    }
    try {
      await _apiService.refuseShiftRequest({
        'approval_request_id': id,
        'reason': reason,
      });
      await getProposedShiftDetail(id);
      Get.back(result: true);
      if (EasyLoading.instance.w != null) {
        EasyLoading.showSuccess('Từ chối thành công!');
      }
    } catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError('Từ chối thất bại: ${e.toString()}');
      }
    } finally {
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<void> deleteShift(int id) async {
    if (EasyLoading.instance.w != null) {
      EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
    }
    try {
      await _apiService.deleteShift(id, {});
      _listShifts.removeWhere((shift) => shift.id == id);
      Get.back(result: true);
      // Get.back();
      await getProposedShiftDetail(id);
      if (EasyLoading.instance.w != null) {
        EasyLoading.showSuccess('Xóa đơn thành công!');
      }
    } catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError('Xóa đơn thất bại: ${e.toString()}');
      }
    } finally {
      if (EasyLoading.instance.w != null) {
        EasyLoading.dismiss();
      }
    }
  }
}
// Future<void> deleteShift(int id) async {
//   EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
//   try {
//     final dynamic response = await _apiService.deleteShift(id, {});
//
//     if (response is Map<String, dynamic> && response.containsKey('result')) {
//       final result = response['result'];
//       if (result != null && result['status'] == 'error') {
//         final errorMessage = result['message'] ?? 'Không thể xóa đơn.';
//         EasyLoading.showError(errorMessage);
//         throw Exception(errorMessage);
//       }
//     }
//     _listShifts.removeWhere((shift) => shift.id == id);
//     Get.back();
//     EasyLoading.showSuccess('Xóa đơn thành công!');
//
//   } catch (e) {
//     if (!EasyLoading.isShow) {
//       EasyLoading.showError('Xóa đơn thất bại: ${e.toString()}');
//     }
//   } finally {
//     if (EasyLoading.isShow) {
//       EasyLoading.dismiss();
//     }
//   }
// }
