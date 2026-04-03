import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BottomActionButtons extends StatelessWidget {
  final LeaveRequestController controller;

  const BottomActionButtons({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 1,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _CancelButton(controller: controller),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _CreateButton(controller: controller),
          ),
        ],
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  final LeaveRequestController controller;

  const _CancelButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        CustomDialog.showAlertDialog(
          context,
          title: 'Thông báo',
          content: 'Bạn có chắc chắn muốn thoát. Dữ liệu sẽ không được lưu lại!',
          positiveAction: () {
            Get.back();
            Get.back();
          },
          negativeAction: () {
            Get.back();
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary,
          ),
        ),
        child: Text(
          'Huỷ',
          textAlign: TextAlign.center,
          style: TextStyles.caption.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  final LeaveRequestController controller;

  const _CreateButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        if (!controller.isEnabled.value) return;
        
        final result = await controller.createLeaveRequest();
        if (result) {
          if (context.mounted) {
            Get.back(result: true);
            CustomSnackbar.showCustomSnackBar(
              context,
              'Đơn nghỉ đã được tạo!',
              SnackbarType.success,
            );
          }
        }
      },
      child: Obx(
        () {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: controller.isEnabled.value 
                  ? AppColors.primary 
                  : const Color(0xFFE8E8E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Tạo mới',
              textAlign: TextAlign.center,
              style: TextStyles.caption.copyWith(
                color: controller.isEnabled.value 
                    ? Colors.white 
                    : const Color(0xFFA4A4A4),
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        },
      ),
    );
  }
}
