import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_checkin_library/config/style/app_colors.dart';
import 'package:face_checkin_library/new_face/controllers/face_check_in_controller.dart';
import 'package:face_checkin_library/map/build_map_preview.dart';
import 'package:face_checkin_library/model/location/attendance_location.dart';
import 'package:face_checkin_library/new_face/widgets/camera_frame/camera_preview_section.dart';
import 'package:face_checkin_library/new_face/widgets/camera_frame/guide_text_section.dart';
import 'package:face_checkin_library/new_face/widgets/camera_frame/map_preview_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class CameraFrame extends StatefulWidget {
  final CameraController controller;
  final VoidCallback onCapture;
  final RxString guideText;
  final RxString address;
  final Rxn<Position> position;
  final List<AttendanceLocation?> listCompanyPosition;
  final VoidCallback onRefreshLocation;
  final RxBool isProcessing;
  final RxBool showRetryButton;

  // Liveness states (optional)
  final RxBool? isLivenessActive;
  final RxDouble? livenessProgress;
  final RxBool? isFaceValid;
  final RxInt? countdownSeconds;

  const CameraFrame({
    super.key,
    required this.controller,
    required this.onCapture,
    required this.guideText,
    required this.address,
    required this.position,
    required this.listCompanyPosition,
    required this.onRefreshLocation,
    required this.isProcessing,
    required this.showRetryButton,
    this.isLivenessActive,
    this.livenessProgress,
    this.isFaceValid,
    this.countdownSeconds,
  });

  @override
  State<CameraFrame> createState() => _CameraFrameState();
}

class _CameraFrameState extends State<CameraFrame> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<FaceCheckInController>(); // đảm bảo controller đã được khởi tạo
    });
  }

  @override
  void dispose() {
    final faceController = Get.find<FaceCheckInController>();
    faceController.stopRealtimeFaceValidation(widget.controller);
    faceController.resetToLivePreview();

    if (faceController.capturedImagePath.value != null) {
      try {
        File(faceController.capturedImagePath.value!).deleteSync();
      } catch (_) {}
    }

    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 120),
                child: Column(
                  children: [
                    const SizedBox(height: 12),

                    // Camera Preview + Overlays
                    Obx(() {
                      final faceCtrl = Get.find<FaceCheckInController>();
                      return CameraPreviewSection(
                        controller: widget.controller,
                        isProcessing: widget.isProcessing,
                        showLivePreview: faceCtrl.showLivePreview,
                        capturedImagePath: faceCtrl.capturedImagePath.value,
                        countdown: widget.countdownSeconds?.value ?? faceCtrl.countdownSeconds.value,
                        isLivenessActive: widget.isLivenessActive?.value ?? faceCtrl.isLivenessActive.value,
                        isFaceValid: widget.isFaceValid?.value ?? faceCtrl.isFaceValid.value,
                        livenessProgress: widget.livenessProgress ?? faceCtrl.livenessProgress,
                      );
                    }),

                    const SizedBox(height: 12),

                    // Guide Text
                    Obx(() {
                      final faceCtrl = Get.find<FaceCheckInController>();
                      return GuideTextSection(
                        guideText: widget.guideText,
                        countdown: widget.countdownSeconds?.value ?? faceCtrl.countdownSeconds.value,
                        isLivenessActive: widget.isLivenessActive?.value ?? faceCtrl.isLivenessActive.value,
                      );
                    }),

                    const SizedBox(height: 16),

                    // Map Preview
                    MapPreviewSection(
                      position: widget.position,
                      address: widget.address,
                      listCompanyPosition: widget.listCompanyPosition,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
