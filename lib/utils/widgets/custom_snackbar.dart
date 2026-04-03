import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class CustomSnackbar {
  const CustomSnackbar._();

  static showCustomSnackBar(
    BuildContext context,
    String message,
    SnackbarType type,
  ) {
    final background = switch (type) {
      SnackbarType.success => AppColors.greenCheck,
      SnackbarType.error => AppColors.darkBackground,
      SnackbarType.warning => AppColors.warning,
    };

    final icon = switch (type) {
      SnackbarType.success => Icons.check_circle,
      SnackbarType.error => Icons.cancel_rounded,
      SnackbarType.warning => Icons.info,
    };

    final maxWidth = MediaQuery.of(context).size.width * 0.9;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        content: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              color: background,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      icon,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        message,
                        softWrap: true,
                        style: TextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum SnackbarType {
  success('success'),
  error('error'),
  warning('warning');

  final String title;
  const SnackbarType(this.title);
}
