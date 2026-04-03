import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/add_maintenance_controller.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DateTimePicker extends StatelessWidget {
  final AddMaintenanceController controller;

  final String hint;

  final bool endDefaultToToday;

  const DateTimePicker({
    super.key,
    required this.controller,
    this.hint = 'dd/mm/yyyy - dd/mm/yyyy',
    this.endDefaultToToday = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        final now = DateTime.now();

        // 1) chọn start
        final start = await CustomDialog.showDatePickerDialog(
          context,
          title: 'Chọn ngày bắt đầu',
          initialDate: controller.startDate.value ?? now,
          lastDate: now.add(const Duration(days: 3650)),
        );
        if (start == null) return;

        controller.startDate.value = start;

        // 2) initialEnd luôn >= start để tránh assert
        final currentEnd = controller.endDate.value;
        final initialEnd = (currentEnd != null && !currentEnd.isBefore(start))
            ? currentEnd
            : (now.isBefore(start) ? start : now);

        // 3) chọn end
        final end = await CustomDialog.showDatePickerDialog(
          context,
          title: 'Chọn ngày kết thúc',
          firstDate: start,
          initialDate: initialEnd,
          lastDate: now.add(const Duration(days: 3650)),
        );

        if (end == null) return;

        if (end.isBefore(start)) {
          Get.snackbar(
            'Lỗi',
            'Ngày kết thúc không được nhỏ hơn ngày bắt đầu.',
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(12),
            duration: const Duration(seconds: 2),
          );
          return;
        }

        controller.endDate.value = end;
        controller.validateForm();
      },
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEBEBEB)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Obx(() {
                final s = controller.startDate.value;
                final e = controller.endDate.value;

                final text = (s == null)
                    ? hint
                    : '${s.dayMonthYear()} - ${(e ?? DateTime.now()).dayMonthYear()}';

                final isPlaceholder = (s == null);

                return Text(
                  text,
                  style: TextStyle(
                    color: isPlaceholder ? Colors.grey : Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                );
              }),
            ),
            const Icon(
              Icons.calendar_month_outlined,
              color: Color(0xFFB71C1C), // đỏ giống icon ảnh
            ),
          ],
        ),
      ),
    );
  }
}