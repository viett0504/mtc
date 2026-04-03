import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class FilterSection extends StatelessWidget {
  final String label;
  final int total;
  final bool? isActive;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const FilterSection({
    super.key,
    this.label = 'Chưa áp dụng',
    this.total = 0,
    required this.onTap,
    this.isActive = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: const Text(
            'Bộ lọc',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  (isActive ?? false) ? 'Đã áp dụng bộ lọc' : label,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: (isActive ?? false) ? Colors.red : Colors.grey,
                  ),
                ),
                (isActive ?? false)
                    ? GestureDetector(
                        onTap: onClear,
                        child: const Icon(Icons.close,
                            size: 18, color: Colors.red),
                      )
                    : const Icon(Icons.chevron_right,
                        size: 20, color: Colors.grey),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Tổng số $total',
            style: TextStyles.bodyText,
          ),
        ),
      ],
    );
  }
}
