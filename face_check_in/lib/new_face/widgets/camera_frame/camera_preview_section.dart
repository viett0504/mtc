import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_checkin_library/config/style/app_colors.dart';
import 'package:face_checkin_library/new_face/widgets/camera_frame/overlays/countdown_overlay.dart';
import 'package:face_checkin_library/new_face/widgets/camera_frame/overlays/liveness_progress_overlay.dart';
import 'package:face_checkin_library/new_face/widgets/camera_frame/overlays/success_checkmark.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CameraPreviewSection extends StatelessWidget {
  final CameraController controller;
  final RxBool isProcessing;
  final RxBool showLivePreview; // RxBool từ controller
  final String? capturedImagePath; // String? từ controller
  final int countdown;
  final bool isLivenessActive;
  final bool isFaceValid;
  final RxDouble livenessProgress;

  const CameraPreviewSection({
    super.key,
    required this.controller,
    required this.isProcessing,
    required this.showLivePreview,
    this.capturedImagePath,
    required this.countdown,
    required this.isLivenessActive,
    required this.isFaceValid,
    required this.livenessProgress,
  });

  @override
  Widget build(BuildContext context) {
    final previewSize = controller.value.previewSize!;

    // Logic màu border y hệt code gốc
    final bool showGreen = countdown > 0;
    final bool showBlue = !showGreen && isLivenessActive;

    final borderColors =
        showGreen
            ? [const Color(0xFF4CAF50), const Color(0xFF66BB6A)]
            : showBlue
            ? [const Color(0xFF2196F3), const Color(0xFF42A5F5)]
            : [AppColors.primary, AppColors.primary.withOpacity(0.6)];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: borderColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow:
            showGreen
                ? [
                  BoxShadow(color: const Color(0xFF4CAF50).withOpacity(0.5), blurRadius: 24, spreadRadius: 4),
                  BoxShadow(color: const Color(0xFF4CAF50).withOpacity(0.3), blurRadius: 40, spreadRadius: 8),
                ]
                : showBlue
                ? [BoxShadow(color: const Color(0xFF2196F3).withOpacity(0.4), blurRadius: 20, spreadRadius: 3)]
                : [],
      ),
      child: Container(
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        padding: const EdgeInsets.all(4),
        child: ClipOval(
          child: SizedBox(
            width: 320,
            height: 320,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Phần hiển thị camera / ảnh chụp - y hệt code gốc
                Container(
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                  child: ClipOval(
                    child: SizedBox(
                      width: 320,
                      height: 320,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: previewSize.height,
                          height: previewSize.width,
                          child: Obx(
                            () =>
                                showLivePreview.value
                                    ? CameraPreview(controller)
                                    : (capturedImagePath != null
                                        ? Transform(
                                          alignment: Alignment.center,
                                          transform:
                                              Matrix4.identity()..scale(
                                                controller.description.lensDirection == CameraLensDirection.front
                                                    ? -1.0
                                                    : 1.0,
                                                1.0,
                                              ),
                                          child: Image.file(File(capturedImagePath!), fit: BoxFit.cover),
                                        )
                                        : CameraPreview(controller)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Liveness progress overlay - chỉ hiện khi cần
                if (isLivenessActive && !isFaceValid && !isProcessing.value && showLivePreview.value && countdown == 0)
                  LivenessProgressOverlay(livenessProgress: livenessProgress),

                // Countdown overlay
                if (countdown > 0 && showLivePreview.value && !isProcessing.value)
                  CountdownOverlay(countdown: countdown),

                // Success checkmark (chỉ khi countdown)
                if (countdown > 0 && showLivePreview.value && !isProcessing.value) const SuccessCheckmark(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
