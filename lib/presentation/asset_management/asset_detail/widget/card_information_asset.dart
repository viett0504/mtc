import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';

class CardInformationAsset extends StatelessWidget {
  final String title;
  final Widget? badge;
  final List<Widget> children;

  const CardInformationAsset({
    super.key,
    required this.title,
    required this.children,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                badge ?? const SizedBox(),
              ],
            ),
          ),
          Divider(color: Colors.grey.shade200, height: 1),
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: children.length,
              itemBuilder: (context, index) {
                final isEven = index % 2 == 0;
                return Container(
                  color: isEven ? Colors.white : const Color(0xFFF9FAFB),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: children[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class RowDataAsset extends StatelessWidget {
  final String label;
  final String? value;
  const RowDataAsset({super.key, required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 5,
          child: Text(
            value ?? "---",
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              height: 1.5,
              color: (value == null || value == "---") ? const Color(0xFF9CA3AF) : const Color(0xFF111827),
            ),
          ),
        ),
      ],
    );
  }
}
