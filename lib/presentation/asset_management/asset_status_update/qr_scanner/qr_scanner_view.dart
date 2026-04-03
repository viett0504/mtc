// presentation/asset_management/asset_status_update/qr_scanner/qr_scanner_view.dart

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/qr_scanner/widgets/scanner_overlay.dart';

class QrScannerView extends StatelessWidget {
  final MobileScannerController scannerController;
  final Animation<double> animation;
  final Animation<double> fadeAnimation;
  final bool isTorchOn;
  final VoidCallback onToggleTorch;
  final VoidCallback onBack;
  final void Function(BarcodeCapture) onDetect;
  final bool isLoading; // Thêm parameter

  const QrScannerView({
    super.key,
    required this.scannerController,
    required this.animation,
    required this.fadeAnimation,
    required this.isTorchOn,
    required this.onToggleTorch,
    required this.onBack,
    required this.onDetect,
    this.isLoading = false, // Default false
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ScannerOverlay(
          scannerController: scannerController,
          animation: animation,
          fadeAnimation: fadeAnimation,
          isTorchOn: isTorchOn,
          onToggleTorch: onToggleTorch,
          onBack: onBack,
          onDetect: onDetect,
        ),
        if (isLoading)
          Container(
            color: Colors.black.withOpacity(0.75),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Loading spinner với gradient
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Text
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Đang xử lý mã QR...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Sub text
                  Text(
                    'Vui lòng chờ trong giây lát',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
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
