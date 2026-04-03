import 'dart:math';
import 'package:base_getx/core/models/attendance_history/attendance_history_model.dart';
import 'package:base_getx/core/models/search_asset/asset_model.dart';
import 'package:base_getx/core/repository/maintenance_request_repo.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/search_asset_widget.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_request_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// =================== CONTROLLER ===================
class AddMaintenanceController extends GetxController {
  final titleController = TextEditingController();
  final RxString operationType = ''.obs;

  // team hiển thị (text)
  final RxString team = ''.obs;

  final RxString dateFinish = ''.obs;
  final assetController = TextEditingController();
  final descriptionController = TextEditingController();
  final statusController = TextEditingController(text: 'Mới');

  // (màn phân công việc sau này dùng)
  final RxList<Map<String, dynamic>> tasks = <Map<String, dynamic>>[].obs;

  final RxList<MaintenanceTeam> maintenanceTeams = <MaintenanceTeam>[].obs;
  final Rxn<MaintenanceTeam> selectedTeamData = Rxn<MaintenanceTeam>();
  final Rxn<AssetModel> selectedAsset = Rxn<AssetModel>();
  final Rxn<Leader> selectedTechnician = Rxn<Leader>();
  final RxInt systemRegistryId = 4.obs; // Giá trị mặc định

  // ====== Schedule data (lịch bảo trì - tự động chọn theo tài sản) ======
  final Rxn<ScheduleItem> selectedSchedule = Rxn<ScheduleItem>();

  // ====== Date range ======
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final completionDate = Rxn<DateTime>();

  // ====== Duration + priority ======
  final duration = Rxn<TimeOfDay>();
  final priority = 0.obs;

  final RxBool isFormValid = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMaintenanceTeams();
    resetAll();

    titleController.addListener(validateForm);
    assetController.addListener(validateForm);

    ever(operationType, (_) => validateForm());
    ever(team, (_) => validateForm());
    ever(selectedTechnician, (_) => validateForm());
    ever(startDate, (_) => validateForm());
    ever(endDate, (_) => validateForm());
    ever(completionDate, (_) => validateForm());
    ever(duration, (_) => validateForm());
    ever(priority, (_) => validateForm());

    // nhận asset truyền từ màn khác (nếu có)
    if (Get.arguments != null && Get.arguments is Map<String, dynamic>) {
      final arguments = Get.arguments as Map<String, dynamic>;
      final int? assetId = arguments['assetId'];
      final String? assetName = arguments['assetName'];
      final String? assetCode = arguments['assetCode'];

      if (assetId != null && assetName != null && assetCode != null) {
        selectedAsset.value = AssetModel(
          id: assetId,
          name: assetName,
          assetCode: assetCode,
        );
        assetController.text = '$assetName ($assetCode)';
      }
    }
  }

  void onTeamSelected(MaintenanceTeam? t) {
    selectedTeamData.value = t;

    team.value = t?.name ?? '';

    selectedTechnician.value = t?.leaderId;

    validateForm();
  }

  Future<void> fetchMaintenanceTeams() async {
    final teams = await MaintenanceRequestRepository.call.getMaintenanceTeams();
    maintenanceTeams.assignAll(teams);
  }

  // ✅ CHỈ GIỮ 1 HÀM
  void onAssetSelected(AssetModel? asset, ScheduleData? schedule) {
    selectedAsset.value = asset;
    assetController.text =
    asset != null ? '${asset.name} (${asset.assetCode})' : '';

    if (schedule != null) {
      selectedSchedule.value = ScheduleItem(id: schedule.id, name: schedule.name);
      print('📅 [Controller] Applied schedule from search: ${schedule.name}');
    } else {
      selectedSchedule.value = null;
      print('📅 [Controller] No schedule available for this asset');
    }

    validateForm();
  }

  void validateForm() {
    isFormValid.value =
        titleController.text.trim().isNotEmpty &&
            selectedAsset.value != null &&
            team.value.trim().isNotEmpty &&
            startDate.value != null &&
            endDate.value != null &&
            operationType.value.trim().isNotEmpty &&
            selectedTechnician.value != null;
  }

  void resetAll() {
    titleController.clear();
    operationType.value = '';
    team.value = '';
    dateFinish.value = '';

    assetController.clear();
    descriptionController.clear();
    statusController.text = 'Mới';


    selectedAsset.value = null;
    selectedTechnician.value = null;
    selectedSchedule.value = null;

    startDate.value = null;
    endDate.value = null;
    completionDate.value = null;

    duration.value = null;
    priority.value = 0;

    tasks.clear();
    validateForm();
  }

  Future<dynamic> createMaintenanceRequest() async {
    if (!isFormValid.value) return null;

    try {
      isLoading.value = true;

      final equipmentId = selectedAsset.value?.id ?? 0;
      final technicianId = selectedTechnician.value?.id ?? 0;

      final scheduleId = selectedSchedule.value?.id ?? 0; // 0 nếu không có schedule
      final maintenanceTeamId = selectedTeamData.value?.id ?? 0;

      final s = startDate.value!;
      final e = endDate.value!;

      final body = <String, dynamic>{
        "name": titleController.text.trim(),
        "equipment_id": equipmentId,
        "request_date": _fmtYYYYMMDD(s),
        "request_date_end": _fmtYYYYMMDD(e),
        "maintenance_type": _mapMaintenanceType(operationType.value),
        "maintenance_team_id": maintenanceTeamId,
        "user_id": technicianId,
        "schedule_date": _fmtYYYYMMDD(s),
        "duration": _durationToHour(duration.value),
        "priority": (priority.value == 0 ? 1 : priority.value).toString(),
        "description": descriptionController.text.trim(),
      };

      if (scheduleId > 0) {
        body["schedule_id"] = scheduleId;
      }

      final dynamic res = await ApiService.call().createMaintenanceRequest(body);

      if (res is Map && res["error"] != null) {
        throw Exception(res["error"].toString());
      }

      final dynamic payload = (res is Map && res["data"] != null)
          ? res["data"]
          : (res is Map &&
          res["result"] is Map &&
          (res["result"] as Map)["data"] != null)
          ? (res["result"] as Map)["data"]
          : (res is Map && res["result"] != null)
          ? res["result"]
          : res;

      EasyLoading.showToast(
        'Thành công',
        toastPosition: EasyLoadingToastPosition.center,
      );
      if (Get.isRegistered<MaintenanceRequestController>()) {
        await MaintenanceRequestController.call.getMaintenanceRequestList('');
      }
      return payload;
    } catch (e) {
      EasyLoading.showToast(
        'Lỗi',
        toastPosition: EasyLoadingToastPosition.center,
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  String _fmtYYYYMMDD(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  String _mapMaintenanceType(String uiValue) {
    final x = uiValue.toLowerCase();
    if (x.contains('phòng') || x.contains('prevent')) return 'preventive';
    if (x.contains('khắc') || x.contains('correct')) return 'corrective';
    return 'preventive';
  }

  double _durationToHour(TimeOfDay? t) {
    if (t == null) return 0;
    return t.hour + (t.minute / 60.0);
  }

  String _genExternalCode() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final r = Random().nextInt(999999).toString().padLeft(6, '0');
    return "$ts-$r";
  }

  @override
  void onClose() {
    titleController.dispose();
    assetController.dispose();
    descriptionController.dispose();
    statusController.dispose();
    super.onClose();
  }
}

class ScheduleItem {
  final int id;
  final String name;
  ScheduleItem({required this.id, required this.name});
}

