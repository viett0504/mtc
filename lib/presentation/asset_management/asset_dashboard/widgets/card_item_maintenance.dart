// lib/widgets/card_item_maintenance.dart
import 'package:base_getx/core/models/asset_dashboard/maintenance_unit_model.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/common/generated/assets.gen.dart';

class CardItemMaintenance extends StatelessWidget {
  final MaintenanceUnit item;
  final Color itemColor;
  final ValueChanged<MaintenanceUnit>? onTapItemUnit;

  const CardItemMaintenance({
    super.key,
    required this.item,
    required this.itemColor,
    this.onTapItemUnit,
  });

  static const _preventiveColor = Color(0xFF5B93FF); // Phòng ngừa
  static const _correctiveColor = Color(0xFFF5B001); // Khắc phục

  @override
  Widget build(BuildContext context) {
    final totalPercent = item.preventivePercent + item.correctivePercent;
    print(" totalPercent: $totalPercent ");
    final hasData = totalPercent > 0;

    return InkWell(
      onTap: () => onTapItemUnit?.call(item),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildProgressBar(hasData),
            const SizedBox(height: 12),
            if (hasData) _buildLegend() else _buildNoDataText(),
            const SizedBox(height: 12),
            Text(
              'Tổng số yêu cầu: ${item.totalAsset}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: itemColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Image(
            image: Assets.images.iconLocation.provider(),
            width: 12,
            height: 12,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            item.name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(bool hasData) {
    if (!hasData) {
      return Container(
        height: 36,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: const Border(left: BorderSide(width: 4, color: _preventiveColor)),
        ),
        alignment: Alignment.center,
        child: const Text(
          'Chưa có dữ liệu',
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
      );
    }

    return Container(
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: const Border(left: BorderSide(width: 4, color: _preventiveColor)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
        child: Row(
          children: [
            _buildSegment(
              percent: item.preventivePercent, //Phòng ngừa present_preventive
              color: _preventiveColor,
              textColor: const Color(0xFF236AF9), // ≈ #5B93FF đậm hơn
            ),
            _buildSegment(
              percent: item.correctivePercent, //Sửa chữa
              color: _correctiveColor,
              textColor: const Color(0xFFFFB700), // ≈ #F5B001 đậm hơn
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegment({
    required double percent,
    required Color color,
    required Color textColor,
  }) {
    if (percent <= 0) return const SizedBox.shrink();

    final flex = (percent * 100).round();

    return Expanded(
      flex: flex,
      child: Container(
        color: color.withOpacity(0.15),
        alignment: Alignment.center,
        child: percent > 0.15
            ? Text(
                '${percent.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildLegend() {
    final items = [
      _LegendItem(
        color: _preventiveColor,
        label: 'Phòng ngừa',
        count: item.preventiveCount,
        percent: item.preventivePercent,
      ),
      _LegendItem(
        color: _correctiveColor,
        label: 'Khắc phục',
        count: item.correctiveCount,
        percent: item.correctivePercent,
      ),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: items.where((e) => e.percent > 0).map((e) => e.build()).toList(),
    );
  }

  Widget _buildNoDataText() {
    return const Text(
      'Chưa có dữ liệu',
      style: TextStyle(fontSize: 11, color: Colors.grey),
    );
  }
}

class _LegendItem {
  final Color color;
  final String label;
  final int count;
  final double percent;

  _LegendItem({
    required this.color,
    required this.label,
    required this.count,
    required this.percent,
  });

  Widget build() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count',
          style: const TextStyle(
            fontSize: 9.5,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
