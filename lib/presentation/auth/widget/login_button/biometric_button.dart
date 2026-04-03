import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/sources/services/biometric/biometric_status.dart';
import 'package:flutter/material.dart';

class BiometricButton extends StatelessWidget {
  final BiometricStatus status;
  final VoidCallback onPressed;

  const BiometricButton({super.key, required this.status, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final bool isFaceID = status.displayName == 'FACE_ID';
    return Container(
      height: 52,
      width: 52,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          isFaceID ? Icons.face_unlock_rounded : Icons.fingerprint,
          color: AppColors.primary,
          size: 28,
        ),
        tooltip: isFaceID ? 'Đăng nhập bằng Face ID' : 'Đăng nhập bằng vân tay',
      ),
    );
  }
}
