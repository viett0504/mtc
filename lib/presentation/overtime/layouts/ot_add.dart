import 'package:base_getx/common/widget/hide_key_board_on_tap.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/overtime/approve_select/approve_selector_widget.dart';
import 'package:base_getx/presentation/overtime/approve_select/approver_selector_controller.dart';
import 'package:base_getx/presentation/overtime/controller.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OTAddPage extends StatefulWidget {
  const OTAddPage({super.key});

  @override
  State<OTAddPage> createState() => _OTAddPageState();
}

class _OTAddPageState extends State<OTAddPage> {
  late ApproverSelectorController approveController;
  late ApproverSelectorController approveControllerV2;
  late OvertimeController controller;

  @override
  void initState() {
    super.initState();
    controller = OvertimeController();
    controller.loadLeaveTypes();

    approveController = Get.put(
      ApproverSelectorController(selectedUser: controller.selectedApprover, tag: 'LevelOne'),
      tag: 'unique_approver_selector', // Có thể không cần nếu không trùng tag
    );
    approveControllerV2 = Get.put(
      ApproverSelectorController(selectedUser: controller.selectedApproverv2, tag: 'LevelTwo'),
      tag: 'unique_approver_selectorv2', // Có thể không cần nếu không trùng tag
    );
    controller.setFullName();
  }

  Widget _buildRequiredTitle(String title) => RichText(
        text: TextSpan(
          text: title,
          style: TextStyles.caption.copyWith(color: Colors.black),
          children: [
            TextSpan(
              text: '*',
              style: TextStyles.title.copyWith(color: AppColors.redError),
            ),
          ],
        ),
      );

  String _calculateTotalTimeOT(DateTime? from, DateTime? to) {
    if (from != null && to != null) {
      Duration difference = to.difference(from);
      if (difference.inHours < 1) {
        return '${difference.inMinutes} phút';
      }
      if (difference.inHours > 24) {
        return '${difference.inDays} ngày';
      }
      return '${difference.inHours}h ${difference.inMinutes % 60} phút';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    DateTime? otDate;
    double? startTime;
    double? endTime;
    return HideKeyboardWidget(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const CustomAppBar('Đăng ký OT'),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRequiredTitle('Tiêu đề'),
                  const SizedBox(
                    height: 8,
                  ),
                  InputTextField(
                    hintText: 'Nhập tiêu đề OT',
                    controller: controller.textFieldOtController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    canRequestFocus: true,
                    filled: true,
                    validator: (text) {
                      if (text == null || text.isEmpty) {
                        return 'Vui lòng nhập tiêu đề OT';
                      }
                      return null;
                    },
                    filledColor: Colors.white,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  _buildRequiredTitle('Nhân viên đăng ký OT'),
                  const SizedBox(
                    height: 8,
                  ),
                  InputTextField(
                    hintText: 'Họ và tên',
                    controller: controller.textFullNameController,
                    readOnly: true,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    canRequestFocus: false,
                    filled: true,
                    filledColor: const Color(0xFFE8E8E8),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  _buildRequiredTitle('Loại OT'),
                  const SizedBox(
                    height: 8,
                  ),
                  Obx(
                    () => DropdownButtonFormField<String>(
                      value: controller.selectedOtType.value,
                      decoration: InputDecoration(
                        hintText: 'Chọn loại OT',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: controller.otTypeList.map((item) {
                        return DropdownMenuItem<String>(
                          value: item['key'],
                          child: Text(item['label']!),
                        );
                      }).toList(),
                      onChanged: controller.setOtType,
                      validator: (value) => value == null ? 'Vui lòng chọn loại OT' : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildRequiredTitle('Ngày OT'),
                  const SizedBox(height: 8),
                  InputTextField(
                    hintText: 'Chọn ngày OT',
                    controller: controller.dateOtController,
                    readOnly: true,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    canRequestFocus: false,
                    validator: (text) {
                      if (text == null || text.isEmpty) {
                        return 'Vui lòng chọn ngày';
                      }
                      return null;
                    },
                    filled: true,
                    filledColor: Colors.white,
                    suffixIcon: const Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.primary,
                    ),
                    onTap: () async {
                      final dateTime = await CustomDialog.showDatePickerDialog(
                        context,
                        title: 'Chọn ngày OT',
                        initialDate: otDate,
                      );
                      if (dateTime == null) return;
                      controller.dateOtController.text = dateTime.dayMonthYear();
                      otDate = dateTime;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRequiredTitle('Giờ bắt đầu'),
                            const SizedBox(height: 8),
                            InputTextField(
                              hintText: 'Bắt đầu',
                              controller: controller.startController,
                              readOnly: true,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              canRequestFocus: false,
                              validator: (text) {
                                if (text == null || text.isEmpty) {
                                  return 'Vui lòng chọn giờ';
                                }
                                return null;
                              },
                              filled: true,
                              filledColor: Colors.white,
                              suffixIcon: const Icon(
                                Icons.access_time_rounded,
                                color: AppColors.primary,
                              ),
                              onTap: () async {
                                var dateTime = await CustomDialog.showTimePickerDialog(
                                  context,
                                  title: 'Chọn giờ bắt đầu',
                                );
                                if (dateTime == null) return;
                                dateTime = dateTime.copyWith(
                                  year: otDate?.year,
                                  month: otDate?.month,
                                  day: otDate?.day,
                                );
                                controller.startController.text = dateTime.hourMinute();
                                startTime = dateTime.hour + dateTime.minute / 60;
                                if (endTime == null) return;
                                controller.totalController.text = _calculateTotalTimeOT(
                                  (otDate ?? DateTime.now()).copyWith(
                                    hour: dateTime.hour,
                                    minute: dateTime.minute,
                                  ),
                                  (otDate ?? DateTime.now()).copyWith(
                                    hour: endTime!.toInt(),
                                    minute: ((endTime! - endTime!.toInt()) * 60).toInt(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRequiredTitle('Giờ kết thúc'),
                            const SizedBox(height: 8),
                            InputTextField(
                              hintText: 'Kết thúc',
                              controller: controller.endController,
                              readOnly: true,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              canRequestFocus: false,
                              validator: (text) {
                                if (text == null || text.isEmpty) {
                                  return 'Vui lòng chọn giờ';
                                }
                                return null;
                              },
                              filled: true,
                              filledColor: Colors.white,
                              suffixIcon: const Icon(
                                Icons.access_time_rounded,
                                color: AppColors.primary,
                              ),
                              onTap: () async {
                                var dateTime = await CustomDialog.showTimePickerDialog(
                                  context,
                                  title: 'Chọn giờ kết thúc',
                                );
                                if (dateTime == null) return;
                                dateTime = dateTime.copyWith(
                                  year: otDate?.year,
                                  month: otDate?.month,
                                  day: otDate?.day,
                                );
                                controller.endController.text = dateTime.hourMinute();
                                endTime = dateTime.hour + dateTime.minute / 60;
                                if (startTime == null) return;
                                controller.totalController.text = _calculateTotalTimeOT(
                                  (otDate ?? DateTime.now()).copyWith(
                                    hour: startTime!.toInt(),
                                    minute: ((startTime! - startTime!.toInt()) * 60).toInt(),
                                  ),
                                  (otDate ?? DateTime.now()).copyWith(
                                    hour: dateTime.hour,
                                    minute: dateTime.minute,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Giờ theo kế hoạch',
                              style: TextStyles.caption.copyWith(color: Colors.black),
                            ),
                            const SizedBox(height: 8),
                            InputTextField(
                              hintText: 'Tổng thời gian OT',
                              controller: controller.totalController,
                              readOnly: true,
                              enable: false,
                              filled: true,
                              filledColor: const Color(0xFFE8E8E8),
                              borderSide: BorderSide.none,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              canRequestFocus: false,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trạng thái',
                              style: TextStyles.caption.copyWith(color: Colors.black),
                            ),
                            const SizedBox(height: 8),
                            InputTextField(
                              hintText: 'Chờ duyệt',
                              controller: controller.statusController,
                              readOnly: true,
                              enable: false,
                              filled: true,
                              filledColor: const Color(0xFFE8E8E8),
                              borderSide: BorderSide.none,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              canRequestFocus: false,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildRequiredTitle('Lý do OT'),
                  const SizedBox(height: 8),
                  InputTextField(
                    hintText: 'Nhập lý do OT',
                    controller: controller.reasonController,
                    padding: const EdgeInsets.all(16),
                    minLine: 5,
                    validator: (text) {
                      if (text == null || text.isEmpty) {
                        return 'Vui lòng nhập lý do';
                      }
                      return null;
                    },
                    filled: true,
                    filledColor: Colors.white,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  _buildRequiredTitle('Phê duyệt cấp 1'),
                  const SizedBox(
                    height: 24,
                  ),
                  ApproveSelectorWidget(
                    controller: approveController,
                    selectedUser: controller.selectedApprover,
                    label: "Chọn người duyệt 1",
                    // validator: (value) => value == null ? 'Vui lòng chọn người duyệt cấp 1' : null,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  _buildRequiredTitle('Phê duyệt cấp 2'),
                  const SizedBox(height: 24),
                  ApproveSelectorWidget(
                    controller: approveControllerV2,
                    selectedUser: controller.selectedApproverv2,
                    // validator: (value) => value == null ? 'Vui lòng chọn người duyệt cấp 2' : null,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final exit = await CustomDialog.showAlertDialog<bool>(
                      context,
                      title: 'Thông báo',
                      content: 'Bạn có chắc chắn muốn thoát. Dữ liệu sẽ không được lưu lại!',
                      negativeAction: () => Get.back(),
                      positiveAction: () => Get.back(result: true),
                    );
                    if (exit == true && context.mounted) {
                      Get.back();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                  child: const Text('Huỷ'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final result = await controller.createOT(
                        otDate!,
                        startTime!,
                        endTime!,
                        controller.reasonController.text,
                      );
                      if (result) {
                        Get.back(result: true);
                        CustomSnackbar.showCustomSnackBar(
                          context,
                          'Đơn OT đã được tạo!',
                          SnackbarType.success,
                        );
                      }
                    }
                  },
                  child: const Text('Tạo mới'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
