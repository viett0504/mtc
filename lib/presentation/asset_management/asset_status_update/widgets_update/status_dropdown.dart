import 'package:base_getx/core/models/asset_lists/asset_condition.dart';
import 'package:flutter/material.dart';

class StatusDropdown extends StatelessWidget {
  final AssetCondition? selectedCondition;
  final Function(AssetCondition?) onChanged;

  const StatusDropdown({
    super.key,
    required this.selectedCondition,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Lọc danh sách hiển thị (bỏ excess)
    final displayItems = AssetCondition.values
        .where((c) => c != AssetCondition.excess)
        .toList();

    // 2. Tránh crash nếu giá trị hiện tại là excess
    final dropdownValue = (selectedCondition == AssetCondition.excess)
        ? null
        : selectedCondition;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFEEEEEE), width: 1),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8, bottom: 4),
              child: Row(
                children: [
                  Text('Tình trạng tài sản',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF212121))),
                  SizedBox(width: 4),
                  Text('*', style: TextStyle(fontSize: 13, color: Colors.red)),
                ],
              ),
            ),
            if (selectedCondition != AssetCondition.excess)
              DropdownButtonHideUnderline(
                child: DropdownButton<AssetCondition>(
                  value: dropdownValue,
                  isExpanded: true,
                  hint: const Text(
                    'Chọn tình trạng',
                    style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  onChanged: onChanged,
                  items: displayItems.map((c) => DropdownMenuItem(
                    value: c,
                    child: _buildItemContent(c),
                  )).toList(),
                  selectedItemBuilder: (context) =>
                      displayItems.map((c) => _buildItemContent(c)).toList(),
                ),
              )
            else
            // ✅ Hiển thị giao diện "Thừa" (ReadOnly) khi trạng thái là excess
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: _buildItemContent(AssetCondition.excess),
              ),
          ],
        ),
      ),
    );
  }

  // ✅ Hàm dùng chung để vẽ nội dung Item (Tránh lặp code 2 lần)
  Widget _buildItemContent(AssetCondition condition) {
    final colors = condition.colors;
    return Row(
      children: [
        Icon(condition.icon, size: 20, color: colors.$2),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            condition.displayName,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: colors.$2),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.$1,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            condition.displayName,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.$2),
          ),
        ),
      ],
    );
  }
}