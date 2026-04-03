import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/common/widget/date_picker_field.dart';
import 'package:base_getx/common/widget/multiline_box.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/repository/maintenance_request_repo.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/add_maintenance_controller.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/datetime_picker.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/maintenance-dropdown.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/priority_picker.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/search_asset_widget.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/search_user_widget.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/time_picker.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/label_text_field.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AddMaintenancePage extends StatefulWidget {
  const AddMaintenancePage({super.key});

  @override
  State<AddMaintenancePage> createState() => _AddMaintenancePageState();
}

class _AddMaintenancePageState extends State<AddMaintenancePage> {
  final RefreshController _refreshController = RefreshController();

  Future<bool?> showCancelLog() {
    return Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 22),
              SvgPicture.asset(
                Assets.images.logoWarning.path,
                width: 40,
                height: 40,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(fontSize: 17, color: Colors.black),
                    children: [
                      TextSpan(text: 'Yêu cầu bảo trì chưa được lưu bạn'),
                      TextSpan(text: '\ncó muốn'),
                      TextSpan(
                          text: ' hủy ',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: 'không ?'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(24)),
                      onTap: () => Get.back(result: false),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'Hủy',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFFBDBDBD)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                      width: 1, height: 58, color: const Color(0xFFE0E0E0)),
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(24)),
                      onTap: () => Get.back(result: true),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'Quay lại',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF8D4B3B)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddMaintenanceController>(
      init: AddMaintenanceController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFf4f6f8),
          appBar: const CustomAppBar('Tạo lệnh bảo trì'),
          body: Column(
            children: [
              Expanded(
                child: SmartRefresher(
                  controller: _refreshController,
                  onRefresh: () async {
                    _refreshController.refreshCompleted();
                  },
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      color: const Color(0xFFF4F6F8),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          Obx(
                            () => Column(
                              children: [
                                LabeledTextField(
                                  label: 'Tiêu đề bảo trì',
                                  controller: controller.titleController,
                                  hintText: 'Nhập tiêu đề bảo trì',
                                  onChanged: (value) =>
                                      controller.validateForm(),
                                ),
                                const SizedBox(height: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Text(
                                          'Tài sản bảo trì',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          '*',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SearchAssetWidget(
                                      onAssetSelected:
                                          controller.onAssetSelected,
                                      selectedAsset:
                                          controller.selectedAsset.value,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Text(
                                          'Lịch bảo trì',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: AppColors.border,
                                      ),
                                      child: Text(
                                        controller.selectedSchedule.value?.name ?? 
                                            (controller.selectedAsset.value != null 
                                                ? 'Không có lịch bảo trì'
                                                : 'Chọn tài sản trước'),
                                        style: TextStyles.caption.copyWith(
                                          color: controller.selectedSchedule.value != null
                                              ? Colors.black
                                              : const Color(0xFFA4A4A4),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Text(
                                          'Ngày yêu cầu',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          '*',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    DateTimePicker(
                                      controller: controller,
                                      hint: 'dd/mm/yyyy - dd/mm/yyyy',
                                      endDefaultToToday: true,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Text(
                                          'Đội bảo trì',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          '*',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    MantenanceDropdown(
                                      selectedValue: controller.team,
                                      hintText: 'Chọn đội bảo trì',
                                      items: controller.maintenanceTeams
                                          .map((e) => e.name)
                                          .where((x) => x.trim().isNotEmpty)
                                          .toList(),
                                      onChanged: (val) {
                                        final selected = controller.maintenanceTeams
                                            .firstWhereOrNull((e) => e.name == val);

                                        if (selected == null) {
                                          controller.onTeamSelected(null);
                                          return;
                                        }

                                        // Map -> TeamData giống onAssetSelected(schedule)
                                        controller.onTeamSelected(
                                          MaintenanceTeam(
                                            id: selected.id ?? 0,
                                            name: selected.name ?? '',
                                            leaderId: selected.leaderId != null
                                                ? Leader(
                                              id: selected.leaderId!.id ?? 0,
                                              name: selected.leaderId!.name ?? '',
                                            )
                                                : null,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        const Text(
                                          'Kiểu bảo trì',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          '*',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    MantenanceDropdown(
                                      selectedValue: controller.operationType,
                                      items: const ['Phòng ngừa', 'Khắc phục'],
                                      hintText: 'Chọn kiểu bảo trì',
                                      leadingBuilder: (x) => Icon(
                                        Icons.circle,
                                        size: 12,
                                        color: x == 'Khắc phục'
                                            ? Colors.red
                                            : Colors.green,
                                      ),
                                      onChanged: (v) {
                                        // TODO xử lý ngoài
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Phụ trách',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      '*',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: AppColors.border,
                                  ),
                                  child: Obx(() {
                                    final technician = controller.selectedTechnician.value;

                                    return Text(
                                      technician?.name ?? 
                                          (controller.selectedTeamData.value != null
                                              ? 'Đội này chưa có leader' 
                                              : 'Chọn đội bảo trì trước'),
                                      style: TextStyles.caption.copyWith(
                                        color: technician != null ? Colors.black : const Color(0xFFA4A4A4),
                                      ),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 8),
                                Obx(() => DatePickerField(
                                  label: 'Ngày hoàn thành',
                                  date: controller.completionDate.value,
                                  hintText: 'dd/mm/yyyy',
                                  onDateChanged: (date) {
                                    controller.completionDate.value = date;
                                    controller.validateForm();
                                  },
                                )),
                                const SizedBox(height: 8),
                                Obx(() => TimePickerFieldWheel(
                                      label: 'Thời lượng',
                                      value: controller.duration.value,
                                      minuteInterval: 1,
                                      alwaysStartFromZero: true,
                                      onChanged: (t) {
                                        controller.duration.value = t;
                                        controller.validateForm();
                                      },
                                    )),
                                const SizedBox(height: 8),
                                Obx(() => PriorityStarPicker(
                                      value: controller.priority.value,
                                      onChanged: (v) {
                                        controller.priority.value = v;
                                        controller.validateForm();
                                      },
                                    )),
                                const SizedBox(height: 8),
                                LabeledTextField(
                                  label: 'Trạng thái',
                                  controller: controller.statusController,
                                  hintText: 'Mới',
                                  enabled: false,
                                  isRequired: false,
                                ),
                                const SizedBox(height: 8),
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Nhập mô tả công việc',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                MultilineBox(
                                  controller: controller.descriptionController,
                                  hintText: 'Nhập mô tả công việc',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Obx(
                () => Container(
                  height: 80,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final ok = await showCancelLog();
                            if (ok == true) {
                              Get.back(); // thoát page
                            }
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
                        child: ElevatedButton(
                          onPressed: controller.isFormValid.value
                              ? () async {
                                  final payload = await controller
                                      .createMaintenanceRequest();
                                  if (payload != null) {
                                    Get.back(result: payload);
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.isFormValid.value
                                ? const Color(0xFF8D2929)
                                : Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: controller.isLoading.value
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                              : const Text(
                            'Lưu',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
