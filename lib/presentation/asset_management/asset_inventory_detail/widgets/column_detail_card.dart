import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class ColumnDetailCard extends StatelessWidget {
  final String title;
  final String value;
  const ColumnDetailCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyles.bodyText.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 13,
                color: const Color(0xFF616161),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyles.text14.copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF212121),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
