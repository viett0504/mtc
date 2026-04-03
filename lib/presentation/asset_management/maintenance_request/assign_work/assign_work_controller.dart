import 'package:base_getx/core/repository/maintenance_request_repo.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssignWorkTaskForm {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final Rx<dynamic> selectedAssignee = Rx<dynamic>(null);

  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
  }
}

class AssignWorkController extends GetxController {
  final int maintenanceId;

  AssignWorkController({required this.maintenanceId});

  final RxList<AssignWorkTaskForm> tasks = <AssignWorkTaskForm>[].obs;
  final RxBool isFormValid = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  /// systemRegistryId dùng cho SearchUserWidget
  final RxInt systemRegistryId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // fetchSystemRegistryId();
    addTask();
  }

  Future<void> fetchSystemRegistryId() async {
    try {
      final response = await ApiService.call().maintenanceRequest();
      systemRegistryId.value = response['system_registry_id'] ?? 4;
    } catch (_) {
      systemRegistryId.value = 4;
    }
  }

  void addTask() {
    final t = AssignWorkTaskForm();
    tasks.add(t);
    validateForm();
  }

  void removeTask(int index) {
    if (tasks.length <= 1) return;
    final t = tasks.removeAt(index);
    t.dispose();
    validateForm();
  }

  void onAssigneeSelected(int index, dynamic user) {
    tasks[index].selectedAssignee.value = user;
    validateForm();
  }

  /// Chỉ cần nhập tên công việc là đủ để bật nút Lưu
  void validateForm() {
    final ok = tasks.isNotEmpty &&
        tasks.every((t) => t.nameController.text.trim().isNotEmpty);
    isFormValid.value = ok;
  }

  Future<void> submitAllTasks() async {
    if (!isFormValid.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final repo = MaintenanceRequestRepository.call;
      for (final task in tasks) {
        final name = task.nameController.text.trim();
        final description = task.descriptionController.text.trim();
        final userId = task.selectedAssignee.value?.id;
        
        print('📝 [AssignWork] Creating task: $name, user: $userId');
        
        await repo.createMaintenanceWorkRequest(
          maintenanceId: maintenanceId,
          name: name,
          description: description.isNotEmpty ? description : null,
          userId: userId,
          state: 'draft',
        );
      }
      Get.back(result: true);
      Get.snackbar(
        'Thành công',
        'Đã phân công công việc',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4CAF50),
        colorText: const Color(0xFFFFFFFF),
      );
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Lỗi',
        'Không thể phân công công việc: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    for (final t in tasks) {
      t.dispose();
    }
    super.onClose();
  }
}
