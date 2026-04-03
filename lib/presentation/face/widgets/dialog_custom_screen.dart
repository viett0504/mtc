import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';

class DialogCustom {
  static Future<void> showPermissionErrorDialog({
    required BuildContext context,
    required Future<void> Function() onRetry,
    required VoidCallback onExit,
    required String message,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Thiếu quyền truy cập'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onExit();
            },
            child: const Text('Thoát'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await onRetry();
            },
            child: const Text('Đi tới cài đặt'),
          ),
        ],
      ),
    );
  }
static Future<void> showLocationErrorDialog({
    required BuildContext context,
    required String title,
    required String message,
    String actionText = 'Mở cài đặt', // ✅ Thêm param này
    VoidCallback? onOpenSettings,
    VoidCallback? onRetry,
    VoidCallback? onExit,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.location_off_rounded, // ✅ Đổi icon phù hợp hơn
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                // ✅ Thêm Expanded để tránh overflow
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          actions: [
            if (onExit != null)
              TextButton(
                onPressed: onExit,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey[600],
                ),
                child: const Text('Thoát'),
              ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF667EEA),
                ),
                child: const Text('Kiểm tra lại'),
              ),
            if (onOpenSettings != null)
              ElevatedButton(
                onPressed: onOpenSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: Text(actionText), // ✅ Dùng text động
              ),
          ],
        );
      },
    );
  }
}
