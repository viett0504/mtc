import 'package:base_getx/presentation/asset_management/add_new_assets/add_new_assets_controller.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DateRangePicker extends StatelessWidget {
  final AddNewAssetsController controller;
  final String startDateLabel;
  final String endDateLabel;

  const DateRangePicker({
    super.key,
    required this.controller,
    required this.startDateLabel,
    required this.endDateLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      startDateLabel,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      '*',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () async {
                    final date = await CustomDialog.showDatePickerDialog(
                      context,
                      title: 'Chọn ngày bắt đầu',
                      initialDate: controller.startDate.value ?? DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (date != null) {
                      controller.startDate.value = date;
                      controller.validateForm();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(
                        () => Text(
                          controller.startDate.value?.dayMonthYear() ??
                              'Chọn ngày',
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                      const Icon(Icons.calendar_month_outlined),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      endDateLabel,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      '*',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () async {
                    final date = await CustomDialog.showDatePickerDialog(
                      context,
                      title: 'Chọn ngày kết thúc',
                      firstDate: controller.startDate.value ?? DateTime.now(),
                      initialDate: controller.endDate.value ??
                          DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      controller.endDate.value = date;
                      controller.validateForm();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(
                        () => Text(
                          controller.endDate.value?.dayMonthYear() ??
                              'Chọn ngày',
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                      const Icon(Icons.calendar_month_outlined),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
