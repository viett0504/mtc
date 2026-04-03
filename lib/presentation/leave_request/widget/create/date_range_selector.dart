import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DateRangeSelector extends StatelessWidget {
  final LeaveRequestController controller;

  const DateRangeSelector({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _DatePickerField(
            label: AppStrings.from,
            controller: controller,
            isStartDate: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _DatePickerField(
            label: AppStrings.to,
            controller: controller,
            isStartDate: false,
          ),
        ),
      ],
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final LeaveRequestController controller;
  final bool isStartDate;

  const _DatePickerField({
    required this.label,
    required this.controller,
    required this.isStartDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$label:',
              style: TextStyles.caption.copyWith(color: AppColors.primary),
            ),
            const SizedBox(width: 3),
            Text(
              '*',
              style: TextStyles.caption.copyWith(color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(
          () => ElevatedButton(
            onPressed: _getOnPressed(context),
            style: ElevatedButton.styleFrom(
              disabledBackgroundColor: const Color(0xFFF5F5F5),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getDisplayText(),
                  style: TextStyles.title2.copyWith(color: _getTextColor()),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  color: _getIconColor(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  VoidCallback? _getOnPressed(BuildContext context) {
    if (isStartDate) {
      return () => _handleStartDatePick(context);
    } else {
      return controller.startDate == null ? null : () => _handleEndDatePick(context);
    }
  }

  Future<void> _handleStartDatePick(BuildContext context) async {
    controller.leaveListController.isRefresh;
    final date = await CustomDialog.showDateTimePickerLeavePage(
      context,
      title: AppStrings.selectDateTimeStart,
      initDate: controller.startDate,
      maxDate: null,
    );

    if (date != null) {
      controller.setStartDate(date);
      if (controller.endDate != null) {
        controller.setEndDate(null);
        if (context.mounted) {
          CustomSnackbar.showCustomSnackBar(
            context,
            'Đã xóa giờ kết thúc do đã chọn lại giờ bắt đầu',
            SnackbarType.success,
          );
        }
      }
      controller.getLeaveType();
    }
  }

  Future<void> _handleEndDatePick(BuildContext context) async {
    final date = await CustomDialog.showDateTimePickerLeavePage(
      context,
      title: AppStrings.selectDateTimeEnd,
      initDate: controller.endDate,
      minDate: DateTime(
        controller.startDate!.year,
        controller.startDate!.month,
        controller.startDate!.day,
      ),
      maxDate: null,
    );

    if (date != null) {
      final start = controller.startDate!;
      controller.setEndDate(date);

      final sameDay = date.year == start.year && date.month == start.month && date.day == start.day;

      if (sameDay && !date.isAfter(start)) {
        if (context.mounted) {
          CustomSnackbar.showCustomSnackBar(
            context,
            date.isAtSameMomentAs(start)
                ? 'Giờ kết thúc không được trùng với giờ bắt đầu'
                : 'Giờ kết thúc phải sau giờ bắt đầu',
            SnackbarType.error,
          );
          controller.setEndDate(null);
        }
        return;
      }
      controller.getLeaveType();
    }
  }

  String _getDisplayText() {
    print("startDatestartDate${controller.startDate}");
    if (isStartDate) {
      return controller.startDate != null ? controller.startDate!.fullDateTimeSlash() : AppStrings.selectTime;
    } else {
      return controller.endDate != null ? controller.endDate!.fullDateTimeSlash() : AppStrings.selectTime;
    }
  }

  Color _getTextColor() {
    if (isStartDate) {
      //   if (controller.leaveType == null) return const Color(0xFF9F9F9F);
      return controller.startDate != null ? Colors.black : const Color(0xFF9F9F9F);
    } else {
      if (controller.startDate == null) {
        return const Color(0xFF9F9F9F);
      }
      return controller.endDate != null ? Colors.black : const Color(0xFF9F9F9F);
    }
  }

  Color? _getIconColor() {
    if (isStartDate) {
      return controller.startDate == null ? const Color(0xFF9F9F9F) : null;
    } else {
      return controller.endDate == null ? const Color(0xFF9F9F9F) : null;
    }
  }
}
