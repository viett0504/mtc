import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/widgets/status_chip_widget.dart';
import 'package:flutter/material.dart';

class InventoryItem {
  final int id;
  final String title;
  final String date;
  final String status;
  final String? creatorName;
  final String startDate;
  final String endDate;

  InventoryItem({
    required this.id,
    required this.title,
    required this.date,
    required this.status,
    this.creatorName,
    required this.startDate,
    required this.endDate,
  });
}

class InventoryCard extends StatelessWidget {
  final InventoryItem item;
  final VoidCallback? onTap;

  const InventoryCard({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // final chipData = _getStatusChipData(item.status);
    final chipData = StatusChipHelper.get(item.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.08),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Icon container với gradient
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFF4E6E4),
                        const Color(0xFFF4E6E4).withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF4E6E4).withOpacity(0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Assets.images.icons.icInventory.svg(
                    width: 28,
                    height: 28,
                  ),
                ),
                const SizedBox(width: 14),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.caption2.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                          letterSpacing: -0.2,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Creator info
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: Colors.black.withOpacity(0.45),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.creatorName ?? 'Người tạo không xác định',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.title.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.black.withOpacity(0.55),
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Date với icon
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: Colors.black.withOpacity(0.45),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Tạo ngày: ${item.date}',
                            style: TextStyles.title.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: Colors.black.withOpacity(0.55),
                              letterSpacing: -0.1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Status chip với icon
                _buildStatusChip(chipData),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(StatusChipData data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: data.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: data.foregroundColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            data.icon,
            size: 14,
            color: data.foregroundColor,
          ),
          const SizedBox(width: 4),
          Text(
            data.label,
            style: TextStyle(
              fontSize: 12,
              color: data.foregroundColor,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

// class _StatusChipData {
//   final String label;
//   final Color backgroundColor;
//   final Color foregroundColor;
//   final IconData icon;

//   _StatusChipData({
//     required this.label,
//     required this.backgroundColor,
//     required this.foregroundColor,
//     required this.icon,
//   });
// }
