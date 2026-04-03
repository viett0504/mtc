import 'package:base_getx/utils/widgets/get_status_assets.dart';
import 'package:flutter/material.dart';

class BuildAssetCard extends StatelessWidget {
  final String? name;
  final String? donViSoHuuName;
  final String? donViSoHuuId;
  final String? assetCode;
  final String? locationName;
  final String? status; // Thêm trạng thái
  final VoidCallback? onTap;

  const BuildAssetCard({
    super.key,
    this.name,
    this.donViSoHuuName,
    this.donViSoHuuId,
    this.assetCode,
    this.locationName,
    this.status, // Thêm trạng thái
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name ?? 'Tên không xác định',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8D2929),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              donViSoHuuName ?? donViSoHuuId ?? '--',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: getStatusColor(status),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status != null ? getStatusText(status) : '--',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.grey.shade200, height: 1),
                const SizedBox(height: 12),

                // Thông tin chi tiết
                _buildInfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Vị trí',
                  value: locationName ?? '--',
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  icon: Icons.qr_code_2_outlined,
                  label: 'Mã tài sản',
                  value: assetCode ?? '--',
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  icon: Icons.settings_outlined,
                  label: 'Mã máy',
                  value: assetCode ?? '--',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.black),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(color: Color(0xFF333333)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
