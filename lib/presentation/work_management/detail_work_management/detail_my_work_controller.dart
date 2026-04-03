import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/core/models/work_management/detail_task_model.dart';
import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:base_getx/core/models/work_management/task_work/update_task_model_request.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';

class DetailWorkController extends GetxController {
  final ProjectTaskRequestModel requestModel;

  DetailWorkController({
    required this.requestModel,
  });

  final Rx<StatusModel?> selectedStatus = Rx<StatusModel?>(null);

  final Rx<DetailTaskModel?> detailTask = Rx<DetailTaskModel?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDetailTask();
  }

  Future<void> fetchDetailTask() async {
    try {
      isLoading.value = true;

      final response = await ApiService.call().getDetailTask(
        requestModel.projectId,
        requestModel.taskId ?? 0,
        requestModel.systemRegistryId,
      );

      final data = response['detail_task'];
      if (data != null && data is List && data.isNotEmpty) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(data.first);
        detailTask.value = DetailTaskModel.fromJson(map);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateTask() async {
    _showLoading(mask: true);
    try {
      isLoading.value = true;
      var startDate = detailTask.value?.plannedDateBegin?.toDateTimeAll();
      var endDate = detailTask.value?.plannedDateEnd?.toDateTimeAll();
      var deadlineDate = detailTask.value?.dateDeadline?.toDateTimeAll();
      var updateTask = UpdateTaskRequestModel(
        systemRegistryId: requestModel.systemRegistryId,
        taskId: requestModel.taskId,
        name: detailTask.value?.name,
        projectId: requestModel.projectId,
        partnerId: detailTask.value?.partnerId,
        userIds: detailTask.value?.userIds.map((e) => e.id).toList(),
        plannedDateBegin: DateFormatterUtil.formatDate(startDate),
        plannedDateEnd: DateFormatterUtil.formatDate(endDate),
        mucDo: detailTask.value?.mucDo,
        dateDeadline: DateFormatterUtil.formatDate(deadlineDate),
        active: true,
        description: detailTask.value?.description,
        // externalCode: 'uuid-xyz',
        stageId: selectedStatus.value?.id ?? 0,
      );
      final response = await ApiService.call().updateTask(updateTask);
      if (response.result.status == 'success') {
        _showToast(
          response.result.message ?? '',
        );
      } else {
        _showToast(
          response.error?.message ?? '',
        );
      }
    } catch (e) {
      _showToast(
        e.toString(),
      );
    } finally {
      isLoading.value = false;
      _dismissLoading();
    }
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

  void _showToast(String msg) {
    if (!Get.testMode) {
      EasyLoading.showToast(
        msg,
        toastPosition: EasyLoadingToastPosition.center,
      );
    }
  }
}
