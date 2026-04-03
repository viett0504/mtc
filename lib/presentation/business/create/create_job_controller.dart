import 'dart:convert';
import 'dart:io';

import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/approver/approver_model.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_category.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_type.dart';
import 'package:base_getx/core/models/business/business_v2/location_model.dart';
import 'package:base_getx/core/models/business/business_v2/transport_model.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/business_repo.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CreateBusinessController extends GetxController {
  // ✅ Inject qua constructor → testable, không phụ thuộc static getter
  final BusinessRepository _businessRepo;

  CreateBusinessController({BusinessRepository? businessRepo})
      : _businessRepo = businessRepo ?? BusinessRepository.call;

  // ─── Observable state ───────────────────────────────────────────────────────
  final uploadedFiles = <PlatformFile>[].obs;

  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final location = ''.obs;
  final reasonController = TextEditingController();
  final locationBusinessController = TextEditingController();

  final businessTripCategories = <BusinessTripCategory>[].obs;
  final allBusinessTripTypes = <BusinessTripType>[].obs;
  final selectedBusinessTripType = Rxn<BusinessTripType>();

  final locations = <LocationModel>[].obs;
  final selectedLocation = Rxn<LocationModel>();

  final transports = <TransportModel>[].obs;
  final selectedTransport = Rxn<TransportModel>();

  Rxn<User> userParentId = Rxn<User>();

  var listApprovers = <ApproverIds>[].obs;
  var selectedApprovers = <UserId?>[].obs;
  var timeDisplays = ''.obs;

  var isWorkFromHome = false.obs;

  // ─── Lifecycle ───────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    isWorkFromHome.value = (Get.arguments as Map?)?['isWorkFromHome'] ?? false;
    fetchBusinessTripCategories();
    loadLocations();
    loadTransports();
  }

  @override
  void onClose() {
    reasonController.dispose();
    locationBusinessController.dispose();
    super.onClose();
  }

  // ─── Computed ────────────────────────────────────────────────────────────────
  double get totalFileSizeKB =>
      uploadedFiles.fold(0, (sum, file) => sum + file.size) / 1024;

  String calculateTime() {
    final start = startDate.value;
    final end = endDate.value;
    if (start == null || end == null) return '';
    final duration = end.difference(start);
    if (duration.isNegative) return 'Ngày không hợp lệ';
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    return days > 0 ? '$days ngày $hours giờ' : '$hours giờ';
  }

  // ─── File handling ────────────────────────────────────────────────────────────
  void setUploadedFile(List<PlatformFile>? file) =>
      uploadedFiles.value = file ?? [];

  void addUploadedFiles(List<PlatformFile> files) {
    for (final file in files) {
      if (!uploadedFiles.any((f) => f.name == file.name && f.size == file.size)) {
        uploadedFiles.add(file);
      }
    }
  }

  Future<List<PlatformFile>> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'doc', 'docx', 'pdf'],
    );
    return result?.files ?? [];
  }

  // ─── Date setters ─────────────────────────────────────────────────────────────
  void setStartDate(DateTime? date) {
    startDate.value = date;
    checkGetApprover();
  }

  void setEndDate(DateTime? date) {
    endDate.value = date;
    checkGetApprover();
  }

  // ─── Data fetching ────────────────────────────────────────────────────────────
  Future<void> fetchBusinessTripCategories() async {
    try {
      _showLoading();
      final response = await _businessRepo.getBusinessTripTypes();
      businessTripCategories.value =
          response.results.where((v) => v.isWfh == isWorkFromHome.value).toList();

      final allTypes = <BusinessTripType>[];
      for (final cat in businessTripCategories) {
        allTypes.addAll(cat.businessTripTypeIds);
      }
      final uniqueTypes = {for (var e in allTypes) e.id: e}.values.toList();
      allBusinessTripTypes.value = uniqueTypes;
      if (uniqueTypes.isNotEmpty) {
        selectedBusinessTripType.value = uniqueTypes.first;
      }
    } finally {
      _dismissLoading();
    }
  }

  Future<void> loadLocations() async {
    try {
      _showLoading();
      final result = await _businessRepo.fetchLocations();
      locations.value = result.results;
      if (locations.isNotEmpty) selectedLocation.value = locations.first;
    } finally {
      _dismissLoading();
    }
  }

  Future<void> loadTransports() async {
    try {
      _showLoading();
      final result = await _businessRepo.fetchTransports();
      transports.value = result.results;
      if (transports.isNotEmpty) selectedTransport.value = transports.first;
    } finally {
      _dismissLoading();
    }
  }

  // ─── Approver logic ───────────────────────────────────────────────────────────
  void loadApprovers(List<ApproverIds> approvers) {
    listApprovers.value = approvers;
    selectedApprovers.value = List<UserId?>.filled(approvers.length, null);
  }

  void checkGetApprover() {
    if (startDate.value != null &&
        endDate.value != null &&
        selectedBusinessTripType.value != null) {
      getApprover();
    }
  }

  Future<void> getApprover() async {
    try {
      _showLoading(mask: true);
      final idCategory = findCategoryIdForSelectedType();
      final response = await _businessRepo.getApprover(
        idCategory ?? 0,
        startDate.value!,
        endDate.value!,
      );
      if (response.result != null) {
        final approver = ApproverModel.fromJson(response.result);
        loadApprovers(approver.approverIds ?? []);
        timeDisplays.value = approver.timeDisplays ?? '';
      } else {
        _clearApprovers();
        _showToast('${response.error?.data?.message}');
      }
    } catch (e) {
      _clearApprovers();
      _showToast('Có lỗi xảy ra, vui lòng kiểm tra lại thời gian, hoặc liên hệ hỗ trợ');
    } finally {
      _dismissLoading();
    }
  }

  void _clearApprovers() {
    listApprovers.clear();
    selectedApprovers.value = [];
    timeDisplays.value = '';
  }

  UserId? getOrSetDefaultApprover({
    required int index,
    required List<UserId> userOptions,
    required UserId? expectedDefault,
  }) {
    if (selectedApprovers.length <= index) {
      final defaultUser = userOptions.firstWhereOrNull(
        (u) => u.id == expectedDefault?.id,
      );
      selectedApprovers.add(defaultUser);
      return defaultUser;
    }
    if (selectedApprovers[index] == null) {
      final defaultUser = userOptions.firstWhereOrNull(
        (u) => u.id == expectedDefault?.id,
      );
      selectedApprovers[index] = defaultUser;
      return defaultUser;
    }
    return selectedApprovers[index];
  }

  void updateSelectedApprover(int index, UserId user) {
    if (index >= 0 && index < selectedApprovers.length) {
      selectedApprovers[index] = user;
    }
  }

  // ─── Selection setters ────────────────────────────────────────────────────────
  void setLocation(LocationModel? loc) => selectedLocation.value = loc;

  void setBusinessTripType(BusinessTripType? type) {
    selectedBusinessTripType.value = type;
    checkGetApprover();
  }

  void setTransport(TransportModel? t) => selectedTransport.value = t;

  // ─── Submit ───────────────────────────────────────────────────────────────────
  Future<bool> createBusiness() async {
    // ── Validation ──
    final start = startDate.value;
    final end = endDate.value;

    if (start == null || end == null) {
      debugPrint('Validation failed: date missing');
      _showError('Chưa chọn ngày giờ!');
      return false;
    }
    if (start.isAfter(end)) {
      debugPrint('Validation failed: start after end');
      _showError('Ngày bắt đầu lớn hơn ngày kết thúc!');
      return false;
    }
    if (start.isAtSameMomentAs(end)) {
      debugPrint('Validation failed: start same as end');
      _showError('Ngày bắt đầu và kết thúc trùng nhau!');
      return false;
    }
    if (selectedLocation.value == null) {
      debugPrint('Validation failed: location missing');
      _showError('Chưa chọn địa điểm!');
      return false;
    }
    final locationStr = locationBusinessController.text.trim();
    if (locationStr.isEmpty && !isWorkFromHome.value) {
      debugPrint('Validation failed: location string missing');
      _showError('Chưa nhập địa điểm!');
      return false;
    }
    if (selectedBusinessTripType.value == null) {
      debugPrint('Validation failed: trip type missing');
      _showError('Chưa chọn loại công tác!');
      return false;
    }
    if (selectedTransport.value == null) {
      debugPrint('Validation failed: transport missing');
      _showError('Chưa chọn phương tiện!');
      return false;
    }
    if (selectedApprovers.isEmpty) {
      debugPrint('Validation failed: approvers empty');
      _showError('Chưa chọn người duyệt!');
      return false;
    }
    if (timeDisplays.isNotEmpty &&
        timeDisplays.value.toLowerCase() == '0 giờ') {
      debugPrint('Validation failed: time display 0');
      _showError('Thời gian làm việc không hợp lệ!');
      return false;
    }

    // ── Build payload ──
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final attachments = <Map<String, dynamic>>[];
    for (final file in uploadedFiles) {
      final bytes = file.bytes ?? await File(file.path!).readAsBytes();
      attachments.add({'name': file.name, 'data': base64Encode(bytes)});
    }

    final categoryId = findCategoryIdForSelectedType();
    final approverIds = selectedApprovers
        .map((v) => [0, 0, {'user_id': v?.id ?? 0, 'state': 'pending'}])
        .toList();

    final data = <String, dynamic>{
      'holiday_status_id': categoryId,
      'date_from': dateFormat.format(start),
      'date_to': dateFormat.format(end),
      'description': reasonController.text.trim(),
      'business_trip_type_id': selectedBusinessTripType.value?.id,
      'approver_ids': approverIds,
      'attachment_ids': attachments,
    };

    if (!isWorkFromHome.value) {
      data['location'] = selectedLocation.value!.id;
      data['location_point'] = locationStr;
      data['transport'] = selectedTransport.value!.tag;
    }

    // ── API call ──
    try {
      _showLoading(mask: true);
      final result = await _businessRepo.createBusinessRaw({'params': data});
      final business = BusinessModel.fromJson(result['result']['data']);
      if (!Get.testMode) {
        Get.back(result: true);
        Get.toNamed(
          Routes.businessDetail,
          arguments: {
            'business': business,
            'isMyRequest': true,
            'isWorkFromHome': isWorkFromHome.value,
          },
        );
      }
      return true;
    } catch (e, stack) {
      debugPrint('createBusiness error: $e\n$stack');
      _showToast('Có lỗi xảy ra');
      return false;
    } finally {
      _dismissLoading();
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────────
  int? findCategoryIdForSelectedType() {
    final type = selectedBusinessTripType.value;
    if (type == null) return null;
    for (final cat in businessTripCategories) {
      if (cat.businessTripTypeIds.any((e) => e.id == type.id)) return cat.id;
    }
    return null;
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
        duration: const Duration(seconds: 3),
        toastPosition: EasyLoadingToastPosition.center,
      );
    }
  }

  void _showError(String msg) {
    if (!Get.testMode) {
      CustomSnackbar.showCustomSnackBar(Get.context!, msg, SnackbarType.error);
    }
  }
}