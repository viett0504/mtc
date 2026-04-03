import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/material.dart';

class ReasonInput extends StatelessWidget {
  final LeaveRequestController controller;

  const ReasonInput({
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
              AppStrings.reasonForLeave,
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
        InputTextField(
          controller: controller.reasonController,
          maxLine: 10,
          filled: true,
          hintText: AppStrings.enterReasonForLeave,
        ),
      ],
    );
  }
}
