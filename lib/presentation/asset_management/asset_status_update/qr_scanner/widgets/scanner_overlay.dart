// lib/presentation/asset_management/asset_status_update/qr_scanner/widgets/scanner_overlay.dart

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/qr_scanner/widgets/border_painter.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/qr_scanner/widgets/hole_clipper.dart';

class ScannerOverlay extends StatelessWidget {
  final MobileScannerController scannerController;
  final Animation<double> animation;
  final Animation<double> fadeAnimation;
  final bool isTorchOn;
  final VoidCallback onToggleTorch;
  final VoidCallback onBack;
  final void Function(BarcodeCapture) onDetect;

  const ScannerOverlay({
    super.key,
    required this.scannerController,
    required this.animation,
    required this.fadeAnimation,
    required this.isTorchOn,
    required this.onToggleTorch,
    required this.onBack,
    required this.onDetect,
  });

  static const double boxSize = 280; // Tăng kích thước box như bạn

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final boxTop = screenSize.height / 2 - boxSize / 2;
    final boxLeft = screenSize.width / 2 - boxSize / 2;

    return Stack(
      children: [
        // Camera scanner
        MobileScanner(
          controller: scannerController,
          onDetect: onDetect,
        ),

        // Dark overlay with gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.6),
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.6),
              ],
            ),
          ),
        ),

        // Hole in the middle
        Center(
          child: ClipPath(
            clipper: HoleClipper(boxSize),
            child: Container(
              color: Colors.black.withOpacity(0.7),
            ),
          ),
        ),

        // Animated glow border
        Center(
          child: AnimatedBuilder(
            animation: fadeAnimation,
            builder: (context, child) {
              return Container(
                width: boxSize + 4,
                height: boxSize + 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(fadeAnimation.value * 0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        // Border corners
        Center(
          child: SizedBox(
            width: boxSize,
            height: boxSize,
            child: CustomPaint(
              painter: BorderPainter(),
            ),
          ),
        ),

        // Scanning line animation
        AnimatedBuilder(
          animation: animation,
          builder: (_, __) {
            return Positioned(
              top: boxTop + animation.value * (boxSize - 4),
              left: boxLeft + 2,
              child: Container(
                width: boxSize - 4,
                height: 3,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppColors.primary.withOpacity(0.8),
                      AppColors.primary,
                      AppColors.primary.withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.6),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        // Top bar với gradient
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.7),
                  Colors.transparent,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildIconButton(
                      icon: Icons.arrow_back_rounded,
                      onPressed: onBack,
                    ),
                    const Expanded(
                      child: Text(
                        "Quét mã tài sản",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    _buildIconButton(
                      icon: isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                      onPressed: onToggleTorch,
                      isActive: isTorchOn,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Instruction với icon
        Positioned(
          top: boxTop + boxSize + 40,
          left: 24,
          right: 24,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.center_focus_strong_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        "Đặt mã QR vào giữa khung để quét",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF212121),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Tips
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      color: Colors.yellow,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Giữ camera cách mã QR 10-20cm",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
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

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    bool isActive = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary.withOpacity(0.2) : Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppColors.primary : Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: isActive ? AppColors.primary : Colors.white,
          size: 24,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
