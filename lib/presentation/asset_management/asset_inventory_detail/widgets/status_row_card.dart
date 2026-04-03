import 'package:base_getx/presentation/asset_management/widgets/status_chip_widget.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/config/style/text_styles.dart';

class StatusRowCard extends StatelessWidget {
  final String title;
  final StatusChipData chipData;

  const StatusRowCard({
    super.key,
    required this.title,
    required this.chipData,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyles.bodyText.copyWith(
                fontWeight: FontWeight.w400,
                color: const Color(0xFF616161),
              ),
            ),

            // STATUS CHIP
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: chipData.backgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                chipData.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: chipData.foregroundColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
