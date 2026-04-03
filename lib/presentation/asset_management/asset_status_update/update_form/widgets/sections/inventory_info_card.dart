// inventory_info_card.dart
import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/models/inventory/asset_scan_qr_updates.dart'; // Import model

/// Widget hiển thị thông tin chi tiết của Phiếu kiểm kê.
class InventoryInfoCard extends StatelessWidget {
  final AssetScanQrData assetData;

  const InventoryInfoCard({
    super.key,
    required this.assetData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFB74D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon Phiếu kiểm kê
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF57C00).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: Color(0xFFF57C00),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              // Tiêu đề
              const Expanded(
                child: Text(
                  'PHIẾU KIỂM KÊ',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF57C00),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Mã phiếu
          _buildInventoryRow(
            'Mã phiếu',
            assetData.inventoryCode,
            Icons.qr_code_2,
          ),
          const SizedBox(height: 8),
          // Ngày kiểm kê
          _buildInventoryRow(
            'Ngày kiểm kê',
            DateFormatterUtil.formatYMD(assetData.inventoryDate) ?? '',
            Icons.calendar_today,
          ),
        ],
      ),
    );
  }

  /// Helper function để xây dựng một dòng thông tin trong card.
  Widget _buildInventoryRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFFF57C00)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFFE65100),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF212121),
            ),
          ),
        ),
      ],
    );
  }
}
