// lib/presentation/asset_management/asset_management_page/components/scan_qr_button.dart
import 'package:base_getx/config/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:base_getx/common/generated/assets.gen.dart';

/// Nút quét QR code để tìm kiếm tài sản nhanh
class ScanQrButton extends StatelessWidget {
  const ScanQrButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Chuyển sang màn hình quét QR
        Get.toNamed(Routes.scanQr);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(top: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: SvgPicture.asset(
          Assets.images.icons.icQrCode.path,
          width: 20,
          height: 20,
          colorFilter: const ColorFilter.mode(
            Colors.black87,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
