import 'dart:ui';

enum AssetStatusType {
  checked, // Đã kiểm kê - Xanh lá
  unchecked, // Chưa kiểm kê - Cam
  checking, // Đang kiểm tra - Xanh dương
  missing, // Thiếu - Đỏ
  damaged, // Hỏng - Tím
}

class AssetItemModel {
  final int id;
  final String name;
  final String status;
  final AssetStatusType statusType;

  AssetItemModel({
    required this.id,
    required this.name,
    required this.status,
    required this.statusType,
  });

  // Lấy màu nền và màu chữ theo loại trạng thái
  (Color bgColor, Color textColor) getStatusColors() {
    switch (statusType) {
      case AssetStatusType.checked:
        return (const Color(0xFFE8F5E9), const Color(0xFF2E7D32)); // Xanh lá
      case AssetStatusType.unchecked:
        // Đã điều chỉnh từ Cam sang Xám
        return (const Color(0xFFF5F5F5), const Color(0xFF616161)); // Xám
      case AssetStatusType.checking:
        return (const Color(0xFFE3F2FD), const Color(0xFF1565C0)); // Xanh dương
      case AssetStatusType.missing:
        return (const Color(0xFFFFEBEE), const Color(0xFFC62828)); // Đỏ
      case AssetStatusType.damaged:
        return (const Color(0xFFF3E5F5), const Color(0xFF6A1B9A)); // Tím
    }
  }
}
