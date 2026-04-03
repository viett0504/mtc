import 'package:flutter/material.dart';

class StatusChipData {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;

  const StatusChipData({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
  });
}

class StatusChipHelper {
  static StatusChipData get(String status) {
    switch (status) {
      case 'plan':
        return const StatusChipData(
          label: 'Kế hoạch',
          backgroundColor: Color(0xFFE0E0E0),
          foregroundColor: Color(0xFF424242),
          icon: Icons.edit_calendar_outlined,
        );

      case 'in_progress':
        return const StatusChipData(
          label: 'Đang thực hiện',
          backgroundColor: Color(0xFFFFF3E0),
          foregroundColor: Color(0xFFEF6C00),
          icon: Icons.hourglass_top_rounded,
        );

      case 'submitted':
        return const StatusChipData(
          label: 'Đã nộp',
          backgroundColor: Color(0xFFE3F2FD),
          foregroundColor: Color(0xFF1976D2),
          icon: Icons.send_rounded,
        );

      case 'approved':
        return const StatusChipData(
          label: 'Đã hoàn tất',
          backgroundColor: Color(0xFFE8F5E9),
          foregroundColor: Color(0xFF2E7D32),
          icon: Icons.check_circle_rounded,
        );

      case 'refused':
        return const StatusChipData(
          label: 'Đã từ chối',
          backgroundColor: Color(0xFFFFEBEE),
          foregroundColor: Color(0xFFD32F2F),
          icon: Icons.cancel_rounded,
        );

      default:
        return StatusChipData(
          label: status,
          backgroundColor: const Color(0xFFF5F5F5),
          foregroundColor: const Color(0xFF616161),
          icon: Icons.info_outline_rounded,
        );
    }
  }
}
