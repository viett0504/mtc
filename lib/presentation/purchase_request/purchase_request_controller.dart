import 'package:base_getx/core/models/purchase/department_response.dart';
import 'package:base_getx/core/models/purchase/purchase_request_list_model.dart';
import 'package:base_getx/core/repository/purchase_repo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PurchaseRequestController extends GetxController {
  final _purchaseRepository = PurchaseRepository.call;
  final Map<String, String> statusMap = {
    '': 'Tất cả',
    'pending': 'Chờ duyệt',
    'approved': 'Đã duyệt',
    'refused': 'Từ chối',
    'cancel': 'Đã hủy',
  };

  final departmentList = [
    'Tất cả',
    'Phòng IT',
    'Phòng hành chính',
    'Phòng y tế',
  ];

  var selectedStatus = ''.obs;
  var selectedDepartment = 'Tất cả'.obs;
  final RxString selectedDepartmentId = '0'.obs;

  final RefreshController refreshController =
      RefreshController(initialRefresh: false);

  int currentPage = 1;
  int pageSize = 20;
  final isLoading = true.obs;
  final RxList<PurchaseRequestModel> filteredModels =
      <PurchaseRequestModel>[].obs;
  final RxList<Department> lstDepartment = <Department>[].obs;
  final RxMap<String, String> departmentMap = <String, String>{}.obs;
  @override
  void onInit() {
    super.onInit();
    getListDepartment();
  }
  Future<void> getListDepartment() async {
    final data = await _purchaseRepository.listDepartment();
    lstDepartment.assignAll(data);

    // Tạo map từ list
    final map = <String, String>{'0': 'Tất cả'}; // Tùy chọn mặc định
    for (final dept in data) {
      map[dept.id.toString()] = dept.name;
    }
    departmentMap.value = map;
  }

  Future<void> getListMyPurchase({
    bool isRefresh = false,
    bool? isMyRequest,
  }) async {
    if (isRefresh) {
      currentPage = 1;
      filteredModels.clear();
    }

    isLoading.value = true;

    try {
      final List<PurchaseRequestModel> data = await ((isMyRequest ?? true)
          ? _purchaseRepository.listMyPurchase(
              page: currentPage,
              size: pageSize,
              status: selectedStatus.value,
              departmentId: int.parse(selectedDepartmentId.value))
          : _purchaseRepository.listPurchase(
              page: currentPage,
              size: pageSize,
              status: selectedStatus.value,
              departmentId: int.parse(selectedDepartmentId.value)));

      if (isRefresh) {
        refreshController.refreshCompleted();
      } else {
        refreshController.loadComplete();
      }

      if (data.isEmpty && !isRefresh) {
        refreshController.loadNoData();
      } else {
        filteredModels.addAll(data);
        currentPage++;
      }
    } catch (e) {
      if (isRefresh) {
        refreshController.refreshFailed();
      } else {
        refreshController.loadFailed();
      }
      print('Error loading purchase list: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void selectStatus(String value) {
    selectedStatus.value = value;
  }

  void selectDepartment(String value) {
    selectedDepartment.value = value;
  }
}
