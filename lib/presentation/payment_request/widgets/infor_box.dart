import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class InfoBox extends StatelessWidget {
  final String title;
  final String? value;
  final Widget? widget;

  const InfoBox({super.key, required this.title, this.value, this.widget});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(title, style: TextStyles.bodyText),
          ),
          Expanded(
            child: Text(
              value ?? '',
              textAlign: TextAlign.right,
              style: TextStyles.caption,
            ),
          ),
          widget ?? const SizedBox()
        ],
      ),
    );
  }
}
