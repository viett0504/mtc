import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/business/create/create_job_controller.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

class SelectDateField extends StatelessWidget {
  final CreateBusinessController controller;
  const SelectDateField({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    final startController = TextEditingController();
    final endController = TextEditingController();

    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  const Text('Từ', style: TextStyles.caption),
                  const SizedBox(width: 5),
                  Text('*', style: TextStyles.caption.copyWith(color: AppColors.redError)),
                ],
              ),
              Obx(() {
                if (controller.startDate.value != null) {
                  startController.text = controller.startDate.value!.fullDateTimeSlash();
                }
                return InputTextField(
                  hintText: 'Chọn thời gian',
                  controller: startController,
                  readOnly: true,
                  canRequestFocus: false,
                  filled: true,
                  filledColor: Colors.white,
                  textStyle: TextStyles.title2,
                  suffixIcon: const Icon(Icons.calendar_month_outlined, color: AppColors.primary),
                  onTap: () async {
                    var dateTime = await CustomDialog.showDateTimePicker(
                      context,
                      title: 'Chọn ngày và giờ bắt đầu',
                      initDate: controller.startDate.value,
                    );
                    if (dateTime != null) controller.setStartDate(dateTime);
                  },
                  validator: (text) => (text == null || text.isEmpty) ? 'Vui lòng chọn ngày giờ' : null,
                );
              }),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  const Text('Đến', style: TextStyles.caption),
                  const SizedBox(width: 5),
                  Text('*', style: TextStyles.caption.copyWith(color: AppColors.redError)),
                ],
              ),
              Obx(() {
                if (controller.endDate.value != null) {
                  endController.text = controller.endDate.value!.fullDateTimeSlash();
                }
                return InputTextField(
                  hintText: 'Chọn thời gian',
                  controller: endController,
                  readOnly: true,
                  canRequestFocus: false,
                  filled: true,
                  filledColor: Colors.white,
                    textStyle: TextStyles.title2,
                  suffixIcon: const Icon(Icons.calendar_month_outlined, color: AppColors.primary),
                  onTap: () async {
                    var dateTime = await CustomDialog.showDateTimePicker(
                      context,
                      title: 'Chọn ngày và giờ kết thúc',
                      initDate: controller.endDate.value,
                    );
                    if (dateTime != null) controller.setEndDate(dateTime);
                  },
                  validator: (text) => (text == null || text.isEmpty) ? 'Vui lòng chọn ngày giờ' : null,
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
