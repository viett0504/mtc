import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MaintenanceRecordItem extends StatelessWidget {
  final Map<String, String> record;
  final VoidCallback? onTap;

  const MaintenanceRecordItem({super.key, required this.record, this.onTap});

  @override
  Widget build(BuildContext context) {
    // final AssetMaintenanceController controller =
    //     Get.find<AssetMaintenanceController>();

    return GestureDetector(
      onTap: onTap ??
          () {
            // controller.selectRecord(record);
            Get.toNamed(
              Routes.maintenanceDetailPage,
              arguments: int.tryParse(record['id'] ?? '0') ?? 0,
            );
          },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(13.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Assets.images.badge.image(
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.broken_image,
                    size: 40,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record['status'] ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildPreventiveStatus(),
                          _buildInProgressStatus(),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tài sản: ${record['asset'] ?? 'Unknown'}\nMã: ${record['code'] ?? 'Unknown'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        record['date'] ?? 'Ngày dự kiến: N/A',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreventiveStatus() {
    final preventive = record['preventive'] ?? 'Unknown';
    final inProgress = record['inprogress'] ?? 'Unknown';
    Color borderColor;
    Color textColor;

    switch (inProgress) {
      case 'Đang thực hiện':
        borderColor = Colors.yellow[900]!;
        textColor = Colors.yellow[900]!;
        break;
      case 'Hoàn thành':
        borderColor = Colors.green[900]!;
        textColor = Colors.green[900]!;
        break;
      default:
        borderColor =
            preventive == 'Phòng ngừa' ? Colors.green : const Color(0xFFF04438);
        textColor =
            preventive == 'Phòng ngừa' ? Colors.green : const Color(0xFFF04438);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        preventive,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInProgressStatus() {
    final inProgress = record['inprogress'] ?? 'Unknown';
    Color backgroundColor;
    Color textColor;

    switch (inProgress) {
      case 'Đang thực hiện':
        backgroundColor = Colors.yellow[100]!;
        textColor = Colors.yellow[900]!;
        break;
      case 'Mới':
        backgroundColor = Colors.grey[300]!;
        textColor = Colors.grey[800]!;
        break;
      case 'Hoàn thành':
        backgroundColor = Colors.green[100]!;
        textColor = Colors.green[900]!;
        break;
      case 'Tạm dừng':
        backgroundColor = Colors.red[100]!;
        textColor = Colors.red[900]!;
        break;
      case 'Đề nghị mới':
        backgroundColor = Colors.red[100]!;
        textColor = Colors.red[900]!;
        break;
      default:
        backgroundColor = Colors.grey[200]!;
        textColor = Colors.grey[700]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        inProgress,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
