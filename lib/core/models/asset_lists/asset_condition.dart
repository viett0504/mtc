import 'package:flutter/material.dart';

enum AssetCondition {
//   notFound, // Chưa tìm thấy
  working, // Đang hoạt động
  damaged, // Hỏng
//   lost, // Thất thoát
  excess, // Thừa
}

extension AssetConditionExtension on AssetCondition {
  String get displayName {
    switch (this) {
      //   case AssetCondition.notFound:
      //     return 'Chưa tìm thấy';
      case AssetCondition.working:
        return 'Đang sử dụng';
      case AssetCondition.damaged:
        return 'Hỏng';
      case AssetCondition.excess:
        return 'Thừa';
    }
  }

  (Color bgColor, Color textColor) get colors {
    switch (this) {
      //   case AssetCondition.notFound:
      //     // Đã điều chỉnh từ Cam sang Xám
      //     return (const Color(0xFFF5F5F5), const Color(0xFF616161)); // Xám
      case AssetCondition.working:
        return (const Color(0xFFE8F5E9), const Color(0xFF2E7D32)); // Xanh lá
      case AssetCondition.damaged:
        return (const Color(0xFFF3E5F5), const Color(0xFF6A1B9A)); // Xám
      case AssetCondition.excess:
        return (const Color(0xFFFFF3E0), const Color(0xFFEF6C00));
    }
  }

  IconData get icon {
    switch (this) {
      //   case AssetCondition.notFound:
      //     return Icons.search_off_rounded;
      case AssetCondition.working:
        return Icons.check_circle_outline_rounded;
      case AssetCondition.damaged:
        return Icons.build_circle_outlined;
      case AssetCondition.excess:
        return Icons.add_circle_outline_rounded;
    }
  }
}

class OwnerUnit {
  final String id;
  final String name;

  OwnerUnit({required this.id, required this.name});
}

// Fake data đơn vị sở hữu
List<OwnerUnit> ownerUnits = [
  OwnerUnit(id: '1', name: 'Phòng Kế toán'),
  OwnerUnit(id: '2', name: 'Phòng Nhân sự'),
  OwnerUnit(id: '3', name: 'Phòng Kinh doanh'),
  OwnerUnit(id: '4', name: 'Phòng Công nghệ thông tin'),
  OwnerUnit(id: '5', name: 'Phòng Hành chính'),
  OwnerUnit(id: '6', name: 'Phòng Marketing'),
];
