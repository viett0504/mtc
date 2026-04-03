import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StatusAndTimeDisplay extends StatelessWidget {
  final LeaveRequestController controller;

  const StatusAndTimeDisplay({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TimeOffDisplay(controller: controller),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: _StatusDisplay(),
        ),
      ],
    );
  }
}

class _TimeOffDisplay extends StatelessWidget {
  final LeaveRequestController controller;

  const _TimeOffDisplay({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.timeOff,
          style: TextStyles.caption.copyWith(
            color: AppColors.primary,
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 11,
          ),
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.border,
          ),
          child: Obx(
            () {
              final timeDisplays = controller.timeDisplays.value;
              return Text(
                timeDisplays.isEmpty ? 'Tổng thời gian nghỉ' : timeDisplays,
                style: TextStyles.caption.copyWith(
                  color: timeDisplays.isEmpty ? const Color(0xFFA4A4A4) : Colors.black,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StatusDisplay extends StatelessWidget {
  const _StatusDisplay();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.status,
          style: TextStyles.caption.copyWith(
            color: AppColors.primary,
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 11,
          ),
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.border,
          ),
          child: const Text(
            'Chờ duyệt',
            style: TextStyles.caption,
          ),
        ),
      ],
    );
  }
}
