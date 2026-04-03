// Hàm xác định màu dựa trên trạng thái
import 'package:flutter/material.dart';

Color getStatusColor(String? status) {
  if (status == null) return Colors.grey;

  switch (status.toLowerCase()) {
    case 'in_use':
      return const Color(0xFF4CAF50); // Green
    case 'maintenance':
    case 'repair':
    case 'warranty':
      return const Color(0xFFFFA726); // Orange
    case 'in_stock':
      return const Color(0xFF42A5F5); // Blue
    case 'pending_liquidation':
      return const Color(0xFFFFB300); // Amber
    case 'liquidated':
    case 'giving':
      return const Color(0xFF9E9E9E); // Grey
    case 'damaged':
    case 'lost':
    case 'not_found':
      return const Color(0xFFE53935); // Red
    case 'excess':
      return const Color(0xFF8E24AA); // Purple
    default:
      return Colors.grey;
  }
}

String getStatusText(String? status) {
  if (status == null) return 'Không xác định';
  switch (status.toLowerCase()) {
    case 'maintenance':
      return 'Đang bảo dưỡng định kỳ';
    case 'repair':
      return 'Đang sửa chữa';
    case 'in_use':
      return 'Đang sử dụng';
    case 'in_stock':
      return 'Chưa sử dụng / Tồn kho';
    case 'warranty':
      return 'Đang bảo hành';
    case 'pending_liquidation':
      return 'Chờ thanh lý';
    case 'liquidated':
      return 'Đã thanh lý';
    case 'lost':
      return 'Thất lạc / Mất thiết bị';
    case 'damaged':
      return 'Hư hỏng';
    case 'giving':
      return 'Biếu / Tặng';
    case 'not_found':
      return 'Không tìm thấy';
    case 'excess':
      return 'Dư thừa';
    default:
      return 'Không xác định';
  }
}
