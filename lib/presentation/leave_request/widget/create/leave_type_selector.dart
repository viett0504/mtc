import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/leave_type/leave_type.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LeaveTypeSelector extends StatelessWidget {
  final LeaveRequestController controller;

  const LeaveTypeSelector({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${AppStrings.typeLeave}:',
              style: TextStyles.caption.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 3),
            Text(
              '*',
              style: TextStyles.caption.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(
          () => IgnorePointer(
            ignoring: !controller.isLeaveTypeEnabled,
            child: Container(
              decoration: BoxDecoration(
                color: controller.leaveTypeBackgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButton<LeaveType>(
                value: controller.leaveType,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: controller.leaveTypeIconColor,
                ),
                isExpanded: true,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(16),
                style: TextStyles.caption.copyWith(
                  color: controller.leaveTypeTextColor,
                ),
                isDense: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                items: controller.typeList
                    .map(
                      (e) => DropdownMenuItem<LeaveType>(
                        value: e,
                        child: Text(e.name),
                      ),
                    )
                    .toList(),
                hint: Text(
                  AppStrings.selectTypeLeave,
                  style: TextStyles.caption.copyWith(
                    color: controller.leaveTypeTextColor,
                  ),
                ),
                onChanged: controller.isLeaveTypeEnabled
                    ? (type) {
                        controller.setTypeList(type);
                        controller.checkGetApprover();
                      }
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
