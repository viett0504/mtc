import 'package:base_getx/core/models/list_assets/list_assets_model.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/asset_image_list.dart';
import 'package:flutter/material.dart';

class AssetCardList extends StatelessWidget {
  final Datum asset;
  final VoidCallback onTap;

  const AssetCardList({
    super.key,
    required this.asset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: _cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Hình ảnh tài sản - FIXED HEIGHT
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: AssetImageWidget(
                base64String: asset.avatar,
                cacheWidth: 400,
                cacheHeight: 250,
              ),
            ),

            // Thông tin chi tiết
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tên tài sản
                  Text(
                    asset.name ?? 'Tên không xác định',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Badge đơn vị sở hữu
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8D2929), Color(0xFFA63535)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      asset.donViSoHuuName ?? (asset.donViSoHuuId?.toString() ?? '--'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Danh mục
                  _buildInfoRow(
                    label: 'Danh mục',
                    value: asset.categoryName ?? '--',
                  ),
                  const SizedBox(height: 8),

                  // Mã tài sản và Mã máy
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoRow(
                          label: 'Mã TS',
                          value: asset.assetCode ?? '--',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInfoRow(
                          label: 'Mã máy',
                          value: asset.qrCode?.toString() ?? asset.assetCode ?? '--',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Vị trí
                  _buildInfoRow(
                    label: 'Vị trí',
                    value: asset.locationName ?? '--',
                    icon: Icons.location_on_outlined,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static final BoxDecoration _cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.06),
        blurRadius: 12,
        offset: const Offset(0, 2),
      ),
    ],
  );

  Widget _buildInfoRow({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: const Color(0xFF999999)),
              const SizedBox(width: 3),
            ],
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1A1A),
                  height: 1.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
