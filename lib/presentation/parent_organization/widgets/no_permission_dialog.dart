import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';

void showNoPermissionDialog(
  BuildContext context, {
  String? message,
  String confirmText = 'Xác nhận',
  VoidCallback? onConfirm,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon cảnh báo
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.redError.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.redError,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),

              // Nội dung linh hoạt
              Text(
                message ?? 'Bạn không có quyền xem nhân viên của người cùng cấp!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),

              // Nút xác nhận
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (onConfirm != null) onConfirm();
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    confirmText,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.redError,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
