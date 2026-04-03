// asset_info_section.dart
import 'package:flutter/material.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/inventory/asset_scan_qr_updates.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/update_form/widgets/info_card.dart';

/// Widget chứa toàn bộ phần thông tin tài sản và trạng thái hiện tại.
class AssetInfoSection extends StatelessWidget {
  final String? assetCode;
  final String? assetName;
  final AssetScanQrData? assetData;

  const AssetInfoSection({
    super.key,
    this.assetCode,
    this.assetName,
    this.assetData,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'THÔNG TIN TÀI SẢN',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF757575),
          ),
        ),
        const SizedBox(height: 12),
        if (assetData != null) ...[
          // Row 1: Mã tài sản và Loại tài sản
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  title: 'Mã tài sản',
                  value: assetData!.assetCode,
                  iconColor: AppColors.primary,
                  isCompact: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InfoCard(
                  title: 'Loại tài sản',
                  value: assetData!.fullAssetCategoryName,
                  iconColor: Colors.orange,
                  isCompact: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Tên tài sản (full width vì có thể dài)
          InfoCard(
            title: 'Tên tài sản',
            value: assetData!.assetName,
            iconColor: Colors.blue,
          ),
          const SizedBox(height: 10),

          // Danh mục (full width vì có thể dài)
          InfoCard(
            title: 'Danh mục',
            value: assetData!.fullCategoryName,
            iconColor: Colors.purple,
          ),
          const SizedBox(height: 10),

          // Row 2: Người quản lý và Đơn vị sở hữu
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  title: 'Người quản lý',
                  value: assetData!.displayAssetEmployee,
                  iconColor: Colors.green,
                  isCompact: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InfoCard(
                  title: 'Đơn vị sở hữu',
                  value: assetData!.assetDonViSoHuuId,
                  iconColor: Colors.teal,
                  isCompact: true,
                ),
              ),
            ],
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  title: 'Mã tài sản',
                  value: assetCode ?? '-',
                  iconColor: AppColors.primary,
                  isCompact: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InfoCard(
                  title: 'Tên tài sản',
                  value: assetName ?? '-',
                  iconColor: Colors.blue,
                  isCompact: true,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
