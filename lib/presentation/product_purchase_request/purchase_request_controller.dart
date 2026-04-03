import 'package:base_getx/core/models/product_purchase_model/product_department_response.dart';
import 'package:base_getx/core/models/product_purchase_model/product_purchase_request_list_model.dart';
import 'package:base_getx/core/repository/product_parchase_repo.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ProductPurchaseListController extends GetxController {
  final _purchaseRepository = ProductPurchaseRepository.call;
  final Map<String, String> statusMap = {
    '': 'Tất cả',
    'pending': 'Chờ duyệt',
    'approved': 'Đã duyệt',
    'refused': 'Từ chối',
    'cancel': 'Đã hủy',

  };

  var selectedStatus = ''.obs;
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
    final map = <String, String>{'0': 'Tất cả'};
    for (final dept in data) {
      if(dept.id != null && dept.name != null){
        map[dept.id.toString()] = dept.name!;
      }
    }
    departmentMap.value = map;
  }

  Future<void> getListPurchase({
    bool isRefresh = false,
    required bool isMyRequest,
  }) async {
    if (isRefresh) {
      currentPage = 1;
      filteredModels.clear();
    }

    isLoading.value = true;

    try {
      final List<PurchaseRequestModel> data = await (isMyRequest
          ? _purchaseRepository.listMyPurchase(
          page: currentPage,
          size: pageSize,
          status: selectedStatus.value,
          departmentId: int.tryParse(selectedDepartmentId.value) ?? 0)
          : _purchaseRepository.listPurchase(
          page: currentPage,
          size: pageSize,
          status: selectedStatus.value,
          departmentId: int.tryParse(selectedDepartmentId.value) ?? 0));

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
}