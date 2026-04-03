import 'package:base_getx/core/sources/services/network_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoadingStatusWidget extends StatelessWidget {
  const LoadingStatusWidget({
    super.key,
    required this.hasNavigated,
  });

  final bool hasNavigated;

  String _getStatusText(bool isConnected, bool hasNavigated) {
    if (hasNavigated) {
      return 'Đã hoàn tất, đang chuyển trang...';
    }
    if (!isConnected) {
      return 'Đang chờ kết nối mạng...';
    }
    return 'Đang kiểm tra xác thực...';
  }

  @override
  Widget build(BuildContext context) {
    // Đảm bảo NetworkController đã được khởi tạo
    final networkController = Get.find<NetworkController>();

    return Obx(() {
      final isConnected = networkController.isConnected.value;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Loading spinner
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                isConnected ? Theme.of(context).primaryColor : Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Status text
          Text(
            _getStatusText(isConnected, hasNavigated),
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    });
  }
}
