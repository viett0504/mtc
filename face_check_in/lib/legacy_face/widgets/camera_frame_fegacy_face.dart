import 'dart:io';
import 'package:camera/camera.dart';
import 'package:face_checkin_library/config/style/app_colors.dart';
import 'package:face_checkin_library/legacy_face/controllers/face_check_in_controller_legacy.dart';
import 'package:face_checkin_library/map/build_map_preview.dart';
import 'package:face_checkin_library/map/map_pattern_painter.dart';
import 'package:face_checkin_library/model/location/attendance_location.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';

class CameraFrameLegacyFace extends StatefulWidget {
  final CameraController controller;
  final VoidCallback onCapture;
  final RxString guideText;
  final RxString address;
  final Rxn<Position> position;
  final List<AttendanceLocation?> listCompanyPosition;
  final VoidCallback onRefreshLocation;
  final RxBool isProcessing;
  final RxBool showRetryButton;

  const CameraFrameLegacyFace({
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
  });

  @override
  State<CameraFrameLegacyFace> createState() => _CameraFrameState();
}

class _CameraFrameState extends State<CameraFrameLegacyFace> {
  late final MapController _mapController;
  FaceCheckInLegacyController? _faceController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _faceController = FaceCheckInLegacyController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _faceController = Get.find<FaceCheckInLegacyController>();
    });
  }

  @override
  void dispose() {
    // Dừng validation
    _faceController?.stopRealtimeFaceValidation(widget.controller);

    // Reset ảnh chụp
    final faceController = Get.find<FaceCheckInLegacyController>();
    faceController.resetToLivePreview();

    // Xóa file tạm (nếu có)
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
    final previewSize = widget.controller.value.previewSize!;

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
                    // ✅ Camera Preview - Cả iOS và Android giống nhau
                    Obx(() {
                      final faceController = Get.find<FaceCheckInLegacyController>();
                      final isProcessing = widget.isProcessing.value;
                      final showGreen = isProcessing;

                      // ✅ Hiển thị live preview hoặc captured image
                      final showLivePreview = faceController.showLivePreview.value;
                      final capturedImagePath = faceController.capturedImagePath.value;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors:
                                showGreen
                                    ? [const Color(0xFF4CAF50), const Color(0xFF66BB6A)]
                                    : [AppColors.primary, AppColors.primary.withValues(alpha: 0.6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow:
                              showGreen
                                  ? [
                                    BoxShadow(
                                      color: const Color(0xFF4CAF50).withValues(alpha: 0.5),
                                      blurRadius: 24,
                                      spreadRadius: 4,
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                                      blurRadius: 40,
                                      spreadRadius: 8,
                                    ),
                                  ]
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
                                            child:
                                                showLivePreview
                                                    ? CameraPreview(widget.controller)
                                                    : (capturedImagePath != null
                                                        ? Transform(
                                                          alignment: Alignment.center,
                                                          transform:
                                                              Matrix4.identity()..scale(
                                                                widget.controller.description.lensDirection ==
                                                                        CameraLensDirection.front
                                                                    ? -1.0 // Flip ngang nếu là camera trước
                                                                    : 1.0,
                                                                1.0,
                                                              ),
                                                          child: Image.file(File(capturedImagePath), fit: BoxFit.cover),
                                                        )
                                                        : CameraPreview(widget.controller)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (isProcessing && showLivePreview)
                                    Positioned(
                                      top: 12,
                                      right: 12,
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 0.0, end: 1.0),
                                        duration: const Duration(milliseconds: 300),
                                        builder: (context, value, child) {
                                          return Transform.scale(
                                            scale: value,
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF4CAF50),
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withValues(alpha: 0.2),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: const Icon(Icons.check, color: Colors.white, size: 24),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),

                    // Guide Text
                    Obx(() {
                      final isProcessing = widget.isProcessing.value;
                      final showGreen = isProcessing;

                      String guideText;
                      if (isProcessing) {
                        guideText = 'Đang xử lý, vui lòng chờ...';
                      } else {
                        guideText = 'Đưa khuôn mặt vào khung hình để chụp';
                      }

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors:
                                showGreen
                                    ? [
                                      const Color(0xFF4CAF50).withValues(alpha: 0.15),
                                      const Color(0xFF4CAF50).withValues(alpha: 0.05),
                                    ]
                                    : [
                                      AppColors.primary.withValues(alpha: 0.1),
                                      AppColors.primary.withValues(alpha: 0.05),
                                    ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                showGreen
                                    ? const Color(0xFF4CAF50).withValues(alpha: 0.4)
                                    : AppColors.primary.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showGreen)
                              const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 18),
                              ),
                            Flexible(
                              child: Text(
                                guideText,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: showGreen ? const Color(0xFF2E7D32) : AppColors.primary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 16),

                    // Map Preview
                    Obx(() {
                      final pos = widget.position.value;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        height: 332,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkText.withValues(alpha: 0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: pos == null ? _buildLoadingState() : _buildMapContent(pos),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // ✅ NÚT CHỤP - Cả iOS và Android: luôn enable (không cần face valid)
            Positioned(
              bottom: 6,
              left: 0,
              right: 0,
              child: Center(
                child: Obx(() {
                  final processing = widget.isProcessing.value;

                  // ✅ Cả iOS và Android: luôn cho phép chụp (không cần face valid)
                  final canCapture = !processing;

                  return GestureDetector(
                    onTap: canCapture ? widget.onCapture : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 75,
                      height: 75,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color:
                                canCapture
                                    ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
                                    : Colors.grey.withValues(alpha: 0.1),
                            blurRadius: canCapture ? 20 : 10,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child:
                          processing
                              ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                    ),
                                    Icon(Icons.camera_alt, size: 20, color: AppColors.primary),
                                  ],
                                ),
                              )
                              : Container(
                                margin: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors:
                                        canCapture
                                            ? [const Color(0xFF4CAF50), const Color(0xFF66BB6A)]
                                            : [Colors.grey.shade400, Colors.grey.shade500],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Icon(Icons.camera_alt, size: 32, color: Colors.white),
                              ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary.withValues(alpha: 0.1), AppColors.primary.withValues(alpha: 0.05)],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Vị trí của bạn',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.orange.shade600),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Đang tải...',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.orange.shade700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: Colors.grey.shade100,
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: MapPatternPainter())),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.location_searching, size: 32, color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Đang xác định vị trí...',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.place, color: Colors.grey.shade400, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Địa chỉ hiện tại',
                      style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 12,
                      width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 12,
                      width: 150,
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapContent(Position pos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary.withValues(alpha: 0.1), AppColors.primary.withValues(alpha: 0.05)],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Vị trí của bạn',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200, width: .5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade600, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Đang theo dõi',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green.shade700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: ClipRRect(
            child: BuildMapPreview(currentPosition: pos, listCompanyPosition: widget.listCompanyPosition, pos: pos),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
          ),
          child: Obx(
            () => Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.place, color: AppColors.primary.withValues(alpha: 0.6), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Địa chỉ hiện tại',
                        style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        widget.address.value,
                        style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
