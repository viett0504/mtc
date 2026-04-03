import 'dart:ui';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';

class MainLoginButton extends StatelessWidget {
  final bool isActive;
  final VoidCallback onPressed;

  const MainLoginButton({super.key, required this.isActive, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: isActive ? AppColors.primary : AppColors.gray,
        foregroundColor: AppColors.lightText,
        elevation: isActive ? 2 : 0,
        shadowColor: isActive ? AppColors.primary.withValues(alpha:0.3) : Colors.transparent,
      ),
      onPressed: isActive ? onPressed : null,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Đăng nhập", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          //   if (isActive) ...[const SizedBox(width: 8), const Icon(Icons.arrow_forward_rounded, size: 20)],
        ],
      ),
    );
  }
}
