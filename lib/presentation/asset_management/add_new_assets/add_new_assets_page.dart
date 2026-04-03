import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/presentation/asset_management/add_new_assets/add_new_assets_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/date_picker_widget.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/step_circle_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/label_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddNewAssets extends StatelessWidget {
  const AddNewAssets({super.key});

  @override
  Widget build(BuildContext context) {
    final AddNewAssetsController controller = Get.put(AddNewAssetsController());

    return Scaffold(
      backgroundColor: const Color(0xFFf4f6f8),
      appBar: const CustomAppBar('Thêm mới tài sản'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(14),
                color: const Color(0xFFF4F6F8),
                child: Column(
                  children: [
                    SizedBox(
                      height: 100,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 20,
                            left: 40,
                            right: 40,
                            child: Obx(
                              () => Row(
                                children: List.generate(
                                  controller.stepTitles.length - 1,
                                  (index) => Expanded(
                                    child: Container(
                                      height: 2,
                                      color: controller.currentStep.value >=
                                                  1 &&
                                              index <
                                                  controller.currentStep.value
                                          ? const Color(0xFF8D2929)
                                          : const Color(0xFFA1EBE),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Obx(
                            () => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(
                                controller.stepTitles.length,
                                (index) => StepCircle(
                                  stepNumber: index + 1,
                                  label: controller.stepTitles[index],
                                  currentStep: controller.currentStep.value,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Obx(
                      () => Column(
                        children: [
                          if (controller.currentStep.value == 0) ...[
                            LabeledTextField(
                              label: 'Mã tài sản',
                              controller: controller.codeController,
                              hintText: 'Mã tự sinh',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Tên tài sản',
                              controller: controller.nameController,
                              hintText: 'Nhập tên tài sản',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Đơn vị sở hữu',
                              controller: controller.ownerController,
                              hintText: 'Tìm kiếm đơn vị sở hữu',
                              icon: 'search',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Vị trí',
                              controller: controller.locationController,
                              hintText: 'Tìm kiếm vị trí',
                              icon: 'search',
                              onChanged: (value) => controller.validateForm(),
                            ),
                          ] else if (controller.currentStep.value == 1) ...[
                            LabeledTextField(
                              label: 'Trọng lượng',
                              controller: controller.weightController,
                              hintText: 'Nhập trọng lượng (kg)',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Công suất động cơ',
                              controller: controller.enginePowerController,
                              hintText: 'Nhập công suất động cơ (kW)',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Dung tích dầu',
                              controller: controller.oilCapacityController,
                              hintText: 'Nhập dung tích (lít)',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Chiều sâu đào tối đa',
                              controller: controller.lengthController,
                              hintText: 'Nhập chiều sâu đào tối đa (m)',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Chiều cao đổ tối đa',
                              controller: controller.heightController,
                              hintText: 'Nhập chiều cao đổ tối đa(m)',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Năm sản xuất',
                              controller: controller.yearController,
                              hintText: 'Nhập năm',
                              onChanged: (value) => controller.validateForm(),
                            ),
                          ] else if (controller.currentStep.value == 2) ...[
                            LabeledTextField(
                              label: 'Nhà cung cấp',
                              controller: controller.insurancePartnerController,
                              hintText: 'Nhập nhà cung cấp',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Số hợp đồng',
                              controller: controller.contractNumberController,
                              hintText: 'Nhập số hợp đồng',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            DateRangePicker(
                              controller: controller,
                              startDateLabel: 'Ngày bắt đầu',
                              endDateLabel: 'Ngày kết thúc',
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Trạng thái',
                              controller: controller.statusController,
                              hintText: '',
                              enabled: false,
                              onChanged: (value) => controller.validateForm(),
                            ),
                          ] else if (controller.currentStep.value == 3) ...[
                            LabeledTextField(
                              label: 'Đơn vị cấp',
                              controller: controller.registerNumberController,
                              hintText: 'Số đăng kiểm',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Số bảo hiểm',
                              controller: controller
                                  .registrationIssuingAuthorityController,
                              hintText: 'Nhập số bảo hiểm',
                              onChanged: (value) => controller.validateForm(),
                            ),
                            const SizedBox(height: 20),
                            DateRangePicker(
                              controller: controller,
                              startDateLabel: 'Ngày cấp',
                              endDateLabel: 'Ngày hết hạn',
                            ),
                            const SizedBox(height: 20),
                            LabeledTextField(
                              label: 'Trạng thái',
                              controller: controller.statusController2,
                              hintText: '',
                              enabled: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.resetAll();
                      Get.offAllNamed(Routes.assetManagementPage);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Hủy',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: controller.isFormValid.value
                          ? controller.onContinue
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.isFormValid.value
                            ? const Color(0xFF8D2929)
                            : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        controller.currentStep.value ==
                                controller.stepTitles.length - 1
                            ? 'Lưu'
                            : 'Tiếp tục',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
