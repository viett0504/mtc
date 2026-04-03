import 'dart:async';
import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/core/models/work_management/detail_task_model.dart';
import 'package:base_getx/core/models/work_management/partner_task_model.dart';
import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:base_getx/core/models/work_management/task_work/update_task_model_request.dart';
import 'package:base_getx/core/models/work_management/user_task_model.dart';
import 'package:base_getx/core/repository/partner_repo.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/presentation/work_management/my_work/task_controller.dart';

class CreateMyWorkController extends GetxController {
  final ProjectTaskRequestModel requestModel;
  final TextEditingController taskNameController = TextEditingController();
  final TextEditingController assigneeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final Rx<StatusModel?> selectedStatus = Rx<StatusModel?>(null);

  PartnerRepository get _partnerRepository => PartnerRepository.call;

  DateTime? startDate;
  DateTime? endDate;
  DateTime? deadline;
  final isFormValid = false.obs;

  String? initialTaskName;
  String? initialDescription;
  DateTime? initialStartDate;
  DateTime? initialEndDate;
  DateTime? initialDeadline;
  List<UserTaskModel> initialSelectedUsers = [];
  MucDoModel? initialMucDo;
  StatusModel? initialStatus;
  PartnerModel? initialSelectedPartner;

  CreateMyWorkController({
    required this.requestModel,
  });

  final Rx<DetailTaskModel?> detailTask = Rx<DetailTaskModel?>(null);
  final RxList<UserTaskModel> selectedUsers = <UserTaskModel>[].obs;
  final Rx<PartnerModel?> selectedPartner = Rx<PartnerModel?>(null);

  final Rx<MucDoModel?> selectedMucDo = Rx<MucDoModel?>(null);
  final Rx<UpdateTaskRequestModel?> updateTaskRequestModel = Rx<UpdateTaskRequestModel?>(null);
  final RxBool isLoading = false.obs;

  void validateForm() {
    isFormValid.value = taskNameController.text.trim().isNotEmpty &&
        startDate != null &&
        endDate != null &&
        selectedMucDo.value != null &&
        deadline != null &&
        selectedStatus.value != null;
  }

  @override
  void onInit() {
    super.onInit();
    updateTaskRequestModel.value = UpdateTaskRequestModel();
    if (requestModel.status?.isNotEmpty ?? false) {
      selectedStatus.value = requestModel.status!.first;
      initialStatus = selectedStatus.value;
      validateForm();
    }
    initialTaskName = taskNameController.text;
    initialDescription = descriptionController.text;
    initialStartDate = startDate;
    initialEndDate = endDate;
    initialDeadline = deadline;
    initialSelectedUsers = List.from(selectedUsers);
    initialMucDo = selectedMucDo.value;
    initialSelectedPartner = selectedPartner.value;
  }

  Timer? _debounce;

  void onSearchChanged(String keyword, int systemRegistryId) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      await getUsers(keyword: keyword, systemRegistryId: systemRegistryId);
    });
  }

  Future<void> getUsers({String? keyword, int? systemRegistryId}) async {
    await _partnerRepository.getUser(
      keyword: keyword,
      systemRegistryId: systemRegistryId,
    );
  }

  bool validateDateOrder(
    DateTime? startDate,
    DateTime? endDate,
    DateTime? deadline,
  ) {
    if (startDate == null || endDate == null || deadline == null) {
      return true;
    }
    if (!startDate.isBefore(endDate) && !startDate.isAtSameMomentAs(endDate)) {
      return false;
    }
    if (deadline.isBefore(startDate)) {
      return false;
    }
    if (!endDate.isBefore(deadline) && !endDate.isAtSameMomentAs(deadline)) {
      return false;
    }
    return true;
  }

  bool hasChanges() {
    return taskNameController.text != initialTaskName ||
        descriptionController.text != initialDescription ||
        startDate != initialStartDate ||
        endDate != initialEndDate ||
        deadline != initialDeadline ||
        selectedUsers.length != initialSelectedUsers.length ||
        !selectedUsers.every(
          (user) => initialSelectedUsers.any((initial) => initial.id == user.id),
        ) ||
        selectedMucDo.value != initialMucDo ||
        selectedStatus.value != initialStatus ||
        selectedPartner.value != initialSelectedPartner;
  }

  Future<void> createMyWork(BuildContext context) async {
    if (!validateDateOrder(startDate, endDate, deadline)) {
      String errorMessage;
      if (deadline != null && startDate != null && deadline!.isBefore(startDate!)) {
        errorMessage = 'Hạn chót không được nhỏ hơn ngày bắt đầu';
      } else {
        errorMessage = 'Ngày kết thúc nhỏ hơn ngày bắt đầu';
      }
      CustomSnackbar.showCustomSnackBar(
        context,
        errorMessage,
        SnackbarType.error,
      );
      return;
    }
    if (selectedStatus.value == null) {
      CustomSnackbar.showCustomSnackBar(
        context,
        'Vui lòng chọn trạng thái',
        SnackbarType.error,
      );
      return;
    }
    // if (selectedPartner.value == null) {
    //   CustomSnackbar.showCustomSnackBar(
    //     context,
    //     'Vui lòng chọn khách hàng',
    //     SnackbarType.error,
    //   );
    //   return;
    // }
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    updateTaskRequestModel.value = updateTaskRequestModel.value?.copyWith(
      systemRegistryId: requestModel.systemRegistryId,
      name: taskNameController.text.toString(),
      projectName: requestModel.projectName,
      projectId: requestModel.projectId,
      partnerId: selectedPartner.value!.id,
      userIds: selectedUsers.map((e) => e.id).toList(),
      plannedDateBegin: DateFormatterUtil.formatDate(startDate),
      plannedDateEnd: DateFormatterUtil.formatDate(endDate),
      dateDeadline: DateFormatterUtil.formatDate(deadline),
      active: true,
      mucDo: selectedMucDo.value,
      description: toHtml(descriptionController.text.toString()),
      stageId: selectedStatus.value!.id,
    );
    if (updateTaskRequestModel.value == null) {
      EasyLoading.dismiss();
      return;
    }
    try {
      final response = await ApiService.call().createTask(updateTaskRequestModel.value!);
      if (response != null && response is Map<String, dynamic>) {
        final result = response['result'];
        if (result != null && result is Map<String, dynamic>) {
          final status = result['status'];
          final message = result['message'];
          if (status == 'success') {
            CustomSnackbar.showCustomSnackBar(
              context,
              message ?? 'Công việc đã được tạo',
              SnackbarType.success,
            );
            final taskController = Get.find<TaskController>();
            await taskController.getListTaskWork(
              model: requestModel,
              isRefresh: true,
            );
            Navigator.pop(context);
          } else {
            CustomSnackbar.showCustomSnackBar(
              context,
              message ?? 'Tạo task thất bại',
              SnackbarType.error,
            );
          }
        } else if (response['error'] != null) {
          final errorMessage = response['error']['message'] ?? 'Có lỗi xảy ra';
          CustomSnackbar.showCustomSnackBar(
            context,
            errorMessage,
            SnackbarType.error,
          );
        } else {
          CustomSnackbar.showCustomSnackBar(
            context,
            'Phản hồi server không hợp lệ',
            SnackbarType.error,
          );
        }
      } else {
        CustomSnackbar.showCustomSnackBar(
          context,
          'Không nhận được phản hồi từ server',
          SnackbarType.error,
        );
      }
    } catch (e, stack) {
      CustomSnackbar.showCustomSnackBar(
        context,
        'Lỗi $e',
        SnackbarType.error,
      );
      EasyLoading.dismiss();
    }
  }

  Future<void> updateTask() async {
    if (selectedStatus.value == null) {
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        'Vui lòng chọn trạng thái',
        SnackbarType.error,
      );
      return;
    }
    if (selectedPartner.value == null) {
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        'Vui lòng chọn khách hàng',
        SnackbarType.error,
      );
      return;
    }
    if (!validateDateOrder(startDate, endDate, deadline)) {
      String errorMessage;
      if (deadline != null && startDate != null && deadline!.isBefore(startDate!)) {
        errorMessage = 'Hạn chót không được nhỏ hơn ngày bắt đầu';
      } else {
        errorMessage = 'Ngày/giờ kết thúc nhỏ hơn ngày bắt đầu';
      }
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        errorMessage,
        SnackbarType.error,
      );
      return;
    }
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    try {
      isLoading.value = true;
      var updateTask = UpdateTaskRequestModel(
        systemRegistryId: requestModel.systemRegistryId,
        taskId: detailTask.value?.id ?? -1,
        name: taskNameController.text.toString(),
        projectId: requestModel.projectId,
        partnerId: selectedPartner.value!.id,
        userIds: selectedUsers.map((e) => e.id).toList(),
        plannedDateBegin: DateFormatterUtil.formatDate(startDate),
        plannedDateEnd: DateFormatterUtil.formatDate(endDate),
        mucDo: selectedMucDo.value,
        dateDeadline: DateFormatterUtil.formatDate(deadline),
        active: true,
        description: toHtml(descriptionController.text),
        stageId: selectedStatus.value!.id,
      );
      final response = await ApiService.call().updateTask(updateTask);
      if (response.result.status == 'success') {
        CustomSnackbar.showCustomSnackBar(
          Get.context!,
          response.result.message ?? 'Công việc đã được cập nhật',
          SnackbarType.success,
        );
        final taskController = Get.find<TaskController>();
        await taskController.getListTaskWork(
          model: requestModel,
          isRefresh: true,
        );
        Get.back();
      } else {
        CustomSnackbar.showCustomSnackBar(
          Get.context!,
          response.error?.message ?? 'Cập nhật công việc thất bại',
          SnackbarType.error,
        );
      }
    } catch (e) {
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        e.toString(),
        SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void populateFromDetail(DetailTaskModel detail) {
    detailTask.value = detail;
    taskNameController.text = detail.name;
    descriptionController.text = stripHtmlTags(detail.description ?? '');
    startDate = detail.plannedDateBegin?.toDateTimeAll();
    endDate = detail.plannedDateEnd?.toDateTimeAll();
    deadline = detail.dateDeadline?.toDateTimeAll();
    selectedUsers.assignAll(detail.userIds);
    selectedPartner.value = detail.partnerId != null
        ? PartnerModel(
            id: detail.partnerId!,
            name: detail.partnerName ?? 'Khách hàng ${detail.partnerId}',
          )
        : null;
    selectedStatus.value = requestModel.status?.firstWhereOrNull(
          (status) => status.id == detail.stageId?.id,
        ) ??
        requestModel.status?.firstOrNull;
    selectedMucDo.value = detail.mucDo;
    updateTaskRequestModel.value = updateTaskRequestModel.value?.copyWith(
      mucDo: detail.mucDo,
      partnerId: detail.partnerId,
    );
    initialTaskName = detail.name;
    initialDescription = detail.description ?? descriptionController.text;
    initialStartDate = startDate;
    initialEndDate = endDate;
    initialDeadline = deadline;
    initialSelectedUsers = List.from(detail.userIds);
    initialMucDo = selectedMucDo.value;
    initialStatus = selectedStatus.value;
    initialSelectedPartner = selectedPartner.value;
    validateForm();
  }

  String stripHtmlTags(String htmlText) {
    final RegExp exp = RegExp(r'<[^>]*>', multiLine: true, caseSensitive: false);
    return htmlText.replaceAll(exp, '').replaceAll(' ', ' ');
  }

  String toHtml(String plainText) {
    return plainText.trim().replaceAll('\n', '<br>');
  }

  void onDispose() {
    _debounce?.cancel();
    taskNameController.dispose();
    assigneeController.dispose();
    descriptionController.dispose();
  }
}
