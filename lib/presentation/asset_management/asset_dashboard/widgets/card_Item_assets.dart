import 'package:base_getx/core/models/asset_dashboard/asset_unit_model.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/common/generated/assets.gen.dart';

class CardItemAssets extends StatelessWidget {
  final AssetUnit item;
  final Color itemColor; // Thay đổi: nhận màu từ bên ngoài
  final ValueChanged<AssetUnit>? onTapItemUnit;

  const CardItemAssets({
    super.key,
    required this.item,
    required this.itemColor, // Thay đổi: bắt buộc truyền màu vào
    required this.onTapItemUnit,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTapItemUnit!(item),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header với icon và tên
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: itemColor, // Dùng màu được truyền vào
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
                      color: Colors.black,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Số lượng tài sản
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(width: 4, color: itemColor), // Dùng màu được truyền vào
                ),
                color: itemColor.withValues(alpha: 0.1), // Dùng màu được truyền vào
              ),
              child: Text(
                item.assetCount.toString().replaceAllMapped(
                      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                      (Match m) => '${m[1]},',
                    ),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: itemColor, // Dùng màu được truyền vào
                ),
              ),
            ),

            // Phần trăm
            if (item.percentUnit != null && item.percentUnit! > 0) ...[
              const SizedBox(height: 12),
              Text(
                "Chiếm ${item.percentUnit!.toStringAsFixed(2)}% với tổng số lượng",
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
