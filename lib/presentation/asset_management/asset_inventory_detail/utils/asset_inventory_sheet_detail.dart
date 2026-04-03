// File: extensions/asset_inventory_sheet_detail_extension.dart
import 'package:base_getx/core/models/inventory/asset_inventory_sheet.dart';
import 'package:intl/intl.dart';

extension AssetInventorySheetDetailExtension on AssetInventorySheetDetail {
  String formatDate(String date) {
    try {
      final DateTime dt = DateTime.parse(date);
      return DateFormat('dd/MM/yyyy').format(dt);
    } catch (e) {
      return date;
    }
  }

  String formatDateTime(String date) {
    try {
      final DateTime dt = DateTime.parse(date);
      return DateFormat('HH:mm dd/MM/yyyy').format(dt);
    } catch (e) {
      return date;
    }
  }

  String? get inventoryMethodLabel {
    switch (inventoryMethod) {
      case 'physical':
        return 'Kiểm kê thực tế';
      case 'location':
        return 'Kiểm kê theo vị trí';
      case 'category':
        return 'Kiểm kê theo danh mục';
      default:
        return inventoryMethod;
    }
  }

  String get stateLabel {
    switch (state) {
      case 'draft':
        return 'Nháp';
      case 'in_progress':
        return 'Đang thực hiện';
      case 'submitted':
        return 'Đã nộp';
      case 'approved':
        return 'Đã phê duyệt';
      case 'done':
        return 'Hoàn tất';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return state;
    }
  }

  String get formattedStartDate => formatDate(startDate);

  String get formattedEndDate => formatDate(endDate);

  String get formattedCreateDate => formatDate(createDate);

  String? get formattedApproveDate => approveDate != null ? formatDate(approveDate!) : null;
}

extension InventoryMessageExtension on InventoryMessage {
  String get formattedDate {
    try {
      final DateTime dt = DateTime.parse(date);
      return DateFormat('HH:mm dd/MM/yyyy').format(dt);
    } catch (e) {
      return date;
    }
  }

  String get cleanBody {
    return body.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&nbsp;', ' ').trim();
  }
}
