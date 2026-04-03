import 'package:face_checkin_library/config/style/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GuideTextSection extends StatelessWidget {
  final RxString guideText;
  final int countdown;
  final bool isLivenessActive;

  const GuideTextSection({super.key, required this.guideText, required this.countdown, required this.isLivenessActive});

  @override
  Widget build(BuildContext context) {
    final showGreen = countdown > 0;
    final showBlue = !showGreen && isLivenessActive;

    Color backgroundColor;
    Color textColor;
    Color borderColor;
    IconData icon;

    if (showGreen) {
      backgroundColor = const Color(0xFF4CAF50).withOpacity(0.15);
      textColor = const Color(0xFF2E7D32);
      borderColor = const Color(0xFF4CAF50).withOpacity(0.4);
      icon = Icons.timer;
    } else if (showBlue) {
      backgroundColor = const Color(0xFF2196F3).withOpacity(0.15);
      textColor = const Color(0xFF1565C0);
      borderColor = const Color(0xFF2196F3).withOpacity(0.4);
      icon = Icons.rotate_left;
    } else {
      backgroundColor = AppColors.primary.withOpacity(0.1);
      textColor = AppColors.primary;
      borderColor = AppColors.primary.withOpacity(0.3);
      icon = Icons.face;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [backgroundColor, backgroundColor.withOpacity(0.5)]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          //   Padding(padding: const EdgeInsets.only(right: 8), child: Icon(icon, color: textColor, size: 18)),
          Flexible(
            child: Obx(
              () => Text(
                guideText.value,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
