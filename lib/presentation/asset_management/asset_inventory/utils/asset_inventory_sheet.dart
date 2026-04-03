import 'package:base_getx/core/models/inventory/asset_inventory_sheet.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory/widgets/inventory_card.dart';

extension AssetInventorySheetExtension on AssetInventorySheet {
  /// Convert to InventoryItem for UI display
  InventoryItem toInventoryItem() {
    return InventoryItem(
      id: id,
      title: name,
      date: _formatDate(createDate),
      status: state,
      creatorName: userId?.name,
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Format date from YYYY-MM-DD to DD/MM/YYYY
  String _formatDate(String date) {
    try {
      final DateTime dt = DateTime.parse(date);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (e) {
      return date;
    }
  }
}
