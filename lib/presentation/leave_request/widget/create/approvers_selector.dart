import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/approver/approver_model.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/presentation/leave_request/widget/approver_selector_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApproversSelector extends StatelessWidget {
  final LeaveRequestController controller;

  const ApproversSelector({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.updateButtonState();
      });

      // Hiển thị message khi chưa đủ thông tin
      if (controller.leaveType == null || controller.startDate == null || controller.endDate == null) {
        return const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Không có dữ liệu người duyệt',
            style: TextStyle(
              color: Color(0xFF9F9F9F),
              fontSize: 14,
            ),
          ),
        );
      }

      return controller.listApprovers.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                controller.listApprovers.length,
                (index) => _ApproverLevelSelector(
                  controller: controller,
                  index: index,
                  approverLevel: controller.listApprovers[index],
                ),
              ),
            )
          : const Align(
              alignment: Alignment.centerLeft,
              child: Text('Không có dữ liệu người duyệt'),
            );
    });
  }
}

class _ApproverLevelSelector extends StatelessWidget {
  final LeaveRequestController controller;
  final int index;
  final dynamic approverLevel;

  const _ApproverLevelSelector({
    required this.controller,
    required this.index,
    required this.approverLevel,
  });

  @override
  Widget build(BuildContext context) {
    final userOptions = approverLevel.userIds ?? [];
    final selectedUser = controller.getOrSetDefaultApprover(
      index: index,
      userOptions: userOptions,
      expectedDefault: UserId(
        id: approverLevel.userId?.id,
        name: approverLevel.userId?.name,
      ),
    );
    final approverLabel = index == 0 ? AppStrings.personalApprove : AppStrings.personalEvaluator;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$approverLabel:',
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
          ApproverDropdown(
            userOptions: userOptions,
            selectedUser: selectedUser,
            onChanged: (user) {
              controller.updateSelectedApprover(index, user);
            },
          ),
        ],
      ),
    );
  }
}
