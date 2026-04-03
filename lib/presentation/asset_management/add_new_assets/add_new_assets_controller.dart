import 'dart:convert';
import 'package:base_getx/common/widget/snackbar_utils.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/add_assets/add_assets_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AddNewAssetsController extends GetxController {
  final nameController = TextEditingController();
  final codeController = TextEditingController();
  final ownerController = TextEditingController();
  final locationController = TextEditingController();
  final weightController = TextEditingController();
  final enginePowerController = TextEditingController();
  final oilCapacityController = TextEditingController();
  final lengthController = TextEditingController();
  final heightController = TextEditingController();
  final yearController = TextEditingController();
  final insurancePartnerController = TextEditingController();
  final contractNumberController = TextEditingController();
  final registerNumberController = TextEditingController();
  final registrationIssuingAuthorityController = TextEditingController();
  final statusController = TextEditingController();
  final statusController2 = TextEditingController();
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  final stepTitles = [
    'Thông tin chung',
    'Thông số kỹ thuật',
    'Bảo hiểm',
    'Đăng kiểm',
  ].obs;

  final currentStep = 0.obs;
  final isFormValid = false.obs;
  final isLoading = false.obs;

  Worker? _startDateWorker;
  Worker? _endDateWorker;

  late ApiService _apiService;

  @override
  void onInit() {
    super.onInit();
    _apiService = ApiService.call();
    resetAll();
    validateForm();
    nameController.addListener(validateForm);
    codeController.addListener(validateForm);
    ownerController.addListener(validateForm);
    locationController.addListener(validateForm);
    weightController.addListener(validateForm);
    enginePowerController.addListener(validateForm);
    oilCapacityController.addListener(validateForm);
    lengthController.addListener(validateForm);
    heightController.addListener(validateForm);
    yearController.addListener(validateForm);
    insurancePartnerController.addListener(validateForm);
    contractNumberController.addListener(validateForm);
    registerNumberController.addListener(validateForm);
    registrationIssuingAuthorityController.addListener(validateForm);
    statusController.addListener(validateForm);
    statusController2.addListener(validateForm);
    _startDateWorker = ever(startDate, (_) => updateStatusAndValidate());
    _endDateWorker = ever(endDate, (_) => updateStatusAndValidate());
  }

  void updateStatusAndValidate() {
    if (endDate.value != null) {
      final now = DateTime.now();
      statusController.text = endDate.value!.isAfter(now) ? 'Còn hạn' : 'Hết hạn';
      statusController2.text = endDate.value!.isAfter(now) ? 'Còn hạn' : 'Hết hạn';
    } else {
      statusController.text = '';
      statusController2.text = '';
    }
    validateForm();
  }

  void validateForm() {
    if (currentStep.value == 0) {
      isFormValid.value = nameController.text.trim().isNotEmpty &&
          codeController.text.trim().isNotEmpty &&
          ownerController.text.trim().isNotEmpty &&
          locationController.text.trim().isNotEmpty;
    } else if (currentStep.value == 1) {
      isFormValid.value = weightController.text.trim().isNotEmpty &&
          enginePowerController.text.trim().isNotEmpty &&
          oilCapacityController.text.trim().isNotEmpty &&
          lengthController.text.trim().isNotEmpty &&
          heightController.text.trim().isNotEmpty &&
          yearController.text.trim().isNotEmpty;
    } else if (currentStep.value == 2) {
      isFormValid.value = insurancePartnerController.text.trim().isNotEmpty &&
          contractNumberController.text.trim().isNotEmpty &&
          startDate.value != null &&
          endDate.value != null &&
          statusController.text.trim().isNotEmpty;
    } else if (currentStep.value == 3) {
      isFormValid.value = registerNumberController.text.trim().isNotEmpty &&
          registrationIssuingAuthorityController.text.trim().isNotEmpty &&
          startDate.value != null &&
          endDate.value != null &&
          statusController2.text.trim().isNotEmpty;
    }
  }

  AssetModel _buildAddAssets() {
    final dateFormatter = DateFormat('yyyy-MM-dd');
    return AssetModel(
      assetCode: codeController.text.trim(),
      name: nameController.text.trim(),
      donViSoHuuId: ownerController.text.trim(),
      locationId: int.tryParse(locationController.text.trim()) ?? 0,
      xTongTrongLuong: weightController.text.trim(),
      xCongSuatKW: enginePowerController.text.trim(),
      xTheTichThungXeGauMay: oilCapacityController.text.trim(),
      xChieuSauLoKhoan: lengthController.text.trim(),
      xChieuCaoLonNhat: heightController.text.trim(),
      namSanXuat: yearController.text.trim(),
      insurancePartnerId: insurancePartnerController.text.trim(),
      insuranceContractNumber: contractNumberController.text.trim(),
      insuranceStartDate: startDate.value != null ? dateFormatter.format(startDate.value!) : '',
      insuranceEndDate: endDate.value != null ? dateFormatter.format(endDate.value!) : '',
      registrationIssuingAuthority: registrationIssuingAuthorityController.text.trim(),
      registerNumber: registerNumberController.text.trim(),
      registrationIssueDate: startDate.value != null ? dateFormatter.format(startDate.value!) : '',
      registrationExpiryDate: endDate.value != null ? dateFormatter.format(endDate.value!) : '',
    );
  }

  Future<void> addNewAsset() async {
    try {
      isLoading.value = true;
      final assetModel = _buildAddAssets();
      final response = await _apiService.addAssets(assetModel);
      if (response['result']?['status'] == 'success') {
        SnackbarUtils.showSuccess('Thêm tài sản thành công');
        resetAll();
        Get.toNamed(Routes.assetManagementPage);
      } else {
        final errorMessage = response['error']?['message'] ?? 'Unknown error';
        SnackbarUtils.showError(
          'Không thể thêm tài sản: $errorMessage',
        );
      }
    } catch (e) {
      final errorMessage = e.toString();
      SnackbarUtils.showError('Đã xảy ra lỗi: $errorMessage');
    } finally {
      isLoading.value = false;
    }
  }

  void resetAll() {
    nameController.clear();
    codeController.clear();
    ownerController.clear();
    locationController.clear();
    weightController.clear();
    enginePowerController.clear();
    oilCapacityController.clear();
    lengthController.clear();
    heightController.clear();
    yearController.clear();
    insurancePartnerController.clear();
    contractNumberController.clear();
    registerNumberController.clear();
    registrationIssuingAuthorityController.clear();
    statusController.clear();
    statusController2.clear();
    startDate.value = null;
    endDate.value = null;
    currentStep.value = 0;
    validateForm();
  }

  void onContinue() {
    if (currentStep.value == 2) {
      startDate.value = null;
      endDate.value = null;
      statusController2.clear();
    }

    if (currentStep.value < stepTitles.length - 1) {
      currentStep.value++;
    } else {
      addNewAsset();
    }
    validateForm();
  }

  @override
  void onClose() {
    nameController.dispose();
    codeController.dispose();
    ownerController.dispose();
    locationController.dispose();
    weightController.dispose();
    enginePowerController.dispose();
    oilCapacityController.dispose();
    lengthController.dispose();
    heightController.dispose();
    yearController.dispose();
    insurancePartnerController.dispose();
    contractNumberController.dispose();
    registerNumberController.dispose();
    registrationIssuingAuthorityController.dispose();
    statusController.dispose();
    statusController2.dispose();
    _startDateWorker?.dispose();
    _endDateWorker?.dispose();
    super.onClose();
  }
}
