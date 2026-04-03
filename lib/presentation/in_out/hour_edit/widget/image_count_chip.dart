import 'package:flutter/material.dart';

class ImageCountChip extends StatelessWidget {
  final int imageCount;
  const ImageCountChip({super.key, required this.imageCount});

  @override
  Widget build(BuildContext context) {
    if (imageCount <= 0) return const SizedBox();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image, size: 16, color: Colors.blue.shade700),
          const SizedBox(width: 6),
          Text(
            '$imageCount ảnh đã chọn',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
