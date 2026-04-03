// base_getx/presentation/splash/widgets/network_status_indicator.dart
import 'package:base_getx/core/sources/services/network_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NetworkStatusIndicator extends StatelessWidget {
  const NetworkStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    // Đảm bảo NetworkController đã được khởi tạo và có thể tìm thấy
    final networkController = Get.find<NetworkController>();

    return Obx(() {
      final isConnected = networkController.isConnected.value;
      final Color color = isConnected ? Colors.green : Colors.red;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isConnected ? Icons.wifi : Icons.wifi_off,
              color: color,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              isConnected ? 'Đã kết nối' : 'Mất kết nối',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    });
  }
}
