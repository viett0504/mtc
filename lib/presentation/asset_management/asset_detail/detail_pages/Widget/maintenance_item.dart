import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';

class MaintenanceItem extends StatelessWidget {
  final String label;
  final String note;
  final String status;
  final String date;

  const MaintenanceItem({
    super.key,
    required this.label,
    required this.note,
    required this.status,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    print("datedatedate$date");
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBadge(
                text: _getMaintenanceTypeDisplay(note),
                config: _getMaintenanceTypeConfig(note),
              ),
              _buildBadge(
                text: _getStatusDisplay(status),
                config: _getStatusConfig(status),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            date.isNotEmpty ? 'Ngày cập nhật: ${DateTime.parse(date).dayMonthYear()}' : 'Ngày cập nhật: --',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // Widget badge tái sử dụng
  Widget _buildBadge({
    required String text,
    required BadgeConfig config,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: config.borderColor),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: config.textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Lấy text hiển thị cho loại bảo trì
  String _getMaintenanceTypeDisplay(String type) {
    switch (type) {
      case 'corrective':
        return 'Khắc phục';
      case 'preventive':
        return 'Phòng ngừa';
      default:
        return type;
    }
  }

  // Lấy text hiển thị cho trạng thái
  String _getStatusDisplay(String status) {
    switch (status) {
      case 'New Request':
        return 'Hoàn thành';
      default:
        return status;
    }
  }

  // Lấy config màu sắc cho loại bảo trì
  BadgeConfig _getMaintenanceTypeConfig(String type) {
    switch (type) {
      case 'corrective':
        return BadgeConfig(
          backgroundColor: Colors.red.shade50,
          borderColor: Colors.red,
          textColor: Colors.red.shade900,
        );
      case 'preventive':
        return BadgeConfig(
          backgroundColor: Colors.green.shade50,
          borderColor: Colors.green,
          textColor: Colors.green.shade900,
        );
      default:
        return BadgeConfig(
          backgroundColor: Colors.grey.shade50,
          borderColor: Colors.grey,
          textColor: Colors.grey.shade700,
        );
    }
  }

  // Lấy config màu sắc cho trạng thái
  BadgeConfig _getStatusConfig(String status) {
    switch (status) {
      case 'New Request':
        return BadgeConfig(
          backgroundColor: const Color(0xFF63C46D),
          borderColor: const Color(0xFF63C46D),
          textColor: const Color(0xFF2e7d32),
        );
      default:
        return BadgeConfig(
          backgroundColor: Colors.grey.shade50,
          borderColor: Colors.grey,
          textColor: Colors.grey.shade700,
        );
    }
  }
}

// Class config cho badge
class BadgeConfig {
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  BadgeConfig({
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });
}
