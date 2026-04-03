
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class LabelAndBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const LabelAndBox({super.key, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyles.text14.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value,style: TextStyles.text14,),
        ],
      ),
    );
  }
}