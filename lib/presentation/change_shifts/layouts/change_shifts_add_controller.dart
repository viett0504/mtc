import 'dart:async';
import 'package:base_getx/core/models/proposed_shift/proposed_shift_model.dart';
import 'package:base_getx/core/models/proposed_shift/shift.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChangeShiftsAddController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final requestDateController = TextEditingController();
  final originalShiftDateController = TextEditingController();
  final proposedShiftDateController = TextEditingController();
  final reasonController = TextEditingController();
  final swapPartnerController = TextEditingController();
  final textFullNameController = TextEditingController();
  final approverController = TextEditingController();

  late final List<ShiftOptionModel> listOptionModel;
  final Rx<ShiftOptionModel?> selectedRequestType = Rx<ShiftOptionModel?>(null);

  final originalShifts = RxList<Shift>([]);
  final proposedShifts = RxList<Shift>([]);
  final selectedOriginalShiftId = Rxn<int>();
  final selectedProposedShiftId = Rxn<int>();

  final isLoadingOriginalShifts = RxBool(false);
  final isLoadingProposedShifts = RxBool(false);

  final Rxn<User> selectedApprover = Rxn<User>();
  final Rx<User?> selectedSwapPartner = Rx<User?>(null);

  bool get isExchangeShift => selectedRequestType.value?.key == 'exchange';
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    listOptionModel = (Get.arguments as List<ShiftOptionModel>?) ?? [];

    if (listOptionModel.isNotEmpty) {
      selectedRequestType.value = listOptionModel.first;
    }
    setFullName();
    // setIdParent();

    requestDateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    originalShiftDateController.addListener(fetchOriginalShifts);
    proposedShiftDateController.addListener(fetchOriginalShifts);

    selectedRequestType.listen((_) {
      if (!isExchangeShift) {
        selectedSwapPartner.value = null;
        swapPartnerController.clear();
      }
      _refetchAllShifts();
    });
    selectedSwapPartner.listen((_) => _refetchAllShifts());

    selectedOriginalShiftId.listen((_) => fetchProposedShifts());
  }

  void _refetchAllShifts() {
    fetchOriginalShifts();
    fetchProposedShifts();
  }

  void setFullName() {
    var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    textFullNameController.text = user.name ?? '';
  }

  Future<void> fetchOriginalShifts() async {
    final originalDate = originalShiftDateController.text;
    final proposedDate = proposedShiftDateController.text;

    originalShifts.clear();
    selectedOriginalShiftId.value = null;
    proposedShifts.clear();
    selectedProposedShiftId.value = null;

    if (originalDate.isEmpty) {
      return;
    }

    if (isExchangeShift && (proposedDate.isEmpty || selectedSwapPartner.value == null)) {
      return;
    }

    isLoadingOriginalShifts.value = true;
    try {
      final user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
      final queryParams = {
        'employee_id': user.employeeId,
        'date_request': originalDate,
        'date_change': proposedDate,
        'slot_change_id': selectedRequestType.value?.key,
        if (isExchangeShift && selectedSwapPartner.value != null) 'employee_change_id': selectedSwapPartner.value!.id,
      };

      final response = await ApiService.call().getAvailableShifts(queryParams);
      if (response is Map<String, dynamic> && response.containsKey('domain_template_ids')) {
        final List<dynamic> shiftData = response['domain_template_ids'];
        originalShifts.assignAll(shiftData.map((json) => Shift.fromJson(json)).toList());
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải ca làm việc ban đầu.');
    } finally {
      isLoadingOriginalShifts.value = false;
    }
  }

  Future<void> fetchProposedShifts() async {
    final originalDate = originalShiftDateController.text;
    final proposedDate = proposedShiftDateController.text;

    proposedShifts.clear();
    selectedProposedShiftId.value = null;

    if (originalDate.isEmpty || proposedDate.isEmpty || selectedOriginalShiftId.value == null) {
      return;
    }

    if (isExchangeShift && selectedSwapPartner.value == null) {
      return;
    }

    isLoadingProposedShifts.value = true;
    try {
      final user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
      final queryParams = {
        'employee_id': user.employeeId,
        'date_request': originalDate,
        'date_change': proposedDate,
        'slot_change_id': selectedRequestType.value?.key,
        'template_change_id': selectedOriginalShiftId.value,
        if (isExchangeShift && selectedSwapPartner.value != null) 'employee_change_id': selectedSwapPartner.value!.id,
      };

      final response = await ApiService.call().getAvailableShifts(queryParams);
      if (response is Map<String, dynamic> && response.containsKey('domain_template_change_ids')) {
        final List<dynamic> shiftData = response['domain_template_change_ids'];
        proposedShifts.assignAll(shiftData.map((json) => Shift.fromJson(json)).toList());
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải ca làm việc đề xuất.');
    } finally {
      isLoadingProposedShifts.value = false;
    }
  }

  void selectSwapPartner(User user) {
    selectedSwapPartner.value = user;
    swapPartnerController.text = "${user.name} - ${user.code ?? ''}";
    Get.back();
  }

  void saveChangeShiftRequest() async {
    UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    if (formKey.currentState!.validate()) {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      try {
        final user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
        if (selectedApprover.value == null) throw Exception('Vui lòng chọn người phê duyệt.');

        final body = {
          "employee_id": user.employeeId,
          "slot_change_id": selectedRequestType.value?.key ?? 'change',
          "date": requestDateController.text,
          "date_request": originalShiftDateController.text,
          "date_change": proposedShiftDateController.text,
          "template_id": selectedProposedShiftId.value,
          "template_change_id": selectedOriginalShiftId.value,
          "reason": reasonController.text,
          "approver_id": selectedApprover.value!.id,
          if (isExchangeShift && selectedSwapPartner.value != null) "employee_change_id": selectedSwapPartner.value!.id,
        };

        final response = await ApiService.call().createChangeShiftRequest(body);
        Get.back();

        if (response is Map<String, dynamic> && response.containsKey('error')) {
          var errorMessage = response['error']['data']['message'] ?? 'Có lỗi xảy ra.';
          if (errorMessage.contains('approval_type_id')) {
            errorMessage = 'Không thể tạo đơn. Vui lòng liên hệ với quản trị viên để được hỗ trợ!';
          }
          EasyLoading.showError('Lỗi: $errorMessage', duration: const Duration(seconds: 2));
        } else {
          Get.back(result: true);
          CustomSnackbar.showCustomSnackBar(
            Get.context!,
            'Tạo thành công',
            SnackbarType.success,
          );
        }
      } catch (e) {
        Get.back();
        CustomSnackbar.showCustomSnackBar(
          Get.context!,
          'Lỗi: ${e.toString()}',
          SnackbarType.error,
        );
      }
    }
  }

  Future<List<User>> searchEmployees(String keyword) async {
    if (keyword.isEmpty) return [];
    try {
      final result = await ApiService.call().getUserManager(
        '{id,name,code,user_id,job_id{id,name},department_id{id,name}}',
        '["|", ["name", "ilike", "$keyword"], ["code", "ilike", "$keyword"]]',
        1,
        20,
      );
      return result.result;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách nhân viên');
      return [];
    }
  }

  Future<List<User>> searchApproverUsers(String keyword) async {
    try {
      final result = await ApiService.call().searchApprovers(
        '{id,name,login,job_title}',
        '["|", ["employee_id.code", "ilike", "$keyword"], ["name", "ilike", "$keyword"]]',
        1,
        20,
      );
      return result.result;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách người phê duyệt');
      return [];
    }
  }

  void selectApprover(User user) {
    selectedApprover.value = user;
    approverController.text = user.name;
    Get.back();
  }

  @override
  void onClose() {
    originalShiftDateController.removeListener(fetchOriginalShifts);
    proposedShiftDateController.removeListener(fetchOriginalShifts);
    requestDateController.dispose();
    originalShiftDateController.dispose();
    proposedShiftDateController.dispose();
    reasonController.dispose();
    swapPartnerController.dispose();
    approverController.dispose();
    super.onClose();
  }
}
