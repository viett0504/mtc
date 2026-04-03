import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class HeadRowDetailCard extends StatelessWidget {
  final String title;
  final String value;
  const HeadRowDetailCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Text(
                title,
                style: TextStyles.bodyText.copyWith(
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF616161),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 7,
              child: Text(
                value,
                style: TextStyles.text14.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: const Color(0xFF212121),
                ),
                textAlign: TextAlign.right,
                softWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
