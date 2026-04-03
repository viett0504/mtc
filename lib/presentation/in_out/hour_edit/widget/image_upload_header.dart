import 'package:base_getx/utils/extensions/file_size_formatter.dart';
import 'package:flutter/material.dart';

class ImageUploadHeader extends StatelessWidget {
  final int imageCount;
  final Future<int> totalSizeFuture;
  final int maxTotalSizeInBytes;

  const ImageUploadHeader({
    super.key,
    required this.imageCount,
    required this.totalSizeFuture,
    required this.maxTotalSizeInBytes,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text.rich(
          TextSpan(
            text: 'Ảnh đính kèm',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
            children: [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
            ],
          ),
        ),
        FutureBuilder<int>(
          future: totalSizeFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData || imageCount == 0 || snapshot.data == 0) {
              return const SizedBox();
            }
            final totalSize = snapshot.data!;
            final percentage = (totalSize / maxTotalSizeInBytes * 100).clamp(0, 100);
            final color = percentage > 80 ? Colors.red : Colors.blue;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.shade200),
              ),
              child: Text(
                '${formatFileSize(totalSize)} / 5 MB', // Dùng hàm tiện ích
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color.shade700,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
