import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart';
import 'package:base_getx/presentation/asset_management/widgets/asset_images.dart';
import 'package:base_getx/presentation/asset_management/widgets/asset_info_row.dart';
import 'package:base_getx/presentation/asset_management/widgets/asset_status_chip.dart';
import 'package:flutter/material.dart';

class AssetHeader extends StatelessWidget {
  final AssetDetails? assetDetails;

  const AssetHeader({
    super.key,
    required this.assetDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AssetImages(avatarBase64: assetDetails?.avatar),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assetDetails?.name ?? '---',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildUnitChip(assetDetails?.donViSoHuuId ?? '---'),
                    ),
                    const SizedBox(width: 8),
                    AssetStatusChip(status: assetDetails?.state),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.grey.shade200, height: 1),
                const SizedBox(height: 12),
                AssetInfoRow(
                  label: 'Vị trí',
                  value: assetDetails?.viTriDetail ?? '---',
                ),
                const SizedBox(height: 8),
                AssetInfoRow(
                  label: 'Mã tài sản',
                  value: assetDetails?.assetCode ?? '---',
                  showMachineCode: true,
                  machineCode: 'Không có dữ liệu', // thay bằng dữ liệu thật nếu có
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitChip(String unit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF8D2929),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        unit,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}
