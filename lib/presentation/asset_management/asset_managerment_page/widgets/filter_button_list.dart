// lib/presentation/asset_management/asset_management_page/components/filter_button.dart
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

/// Nút mở bộ lọc tài sản (Filter) - Tái sử dụng được
class FilterButton extends StatelessWidget {
  final String label;
  final String appliedText;
  final String notAppliedText;
  final bool isApplied;
  final VoidCallback onTap;

  const FilterButton({
    super.key,
    required this.label,
    required this.appliedText,
    required this.notAppliedText,
    required this.isApplied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyles.caption2.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Text(
                  isApplied ? appliedText : notAppliedText,
                  style: TextStyles.caption2.copyWith(
                    color: Colors.black38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios_outlined,
                  size: 10,
                  color: Colors.black54,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
