import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class StatusWidget extends StatelessWidget {
  final String? status;
  final Color? color;
  final Color? textColor;
  final double? fontSize;

  const StatusWidget(
      {super.key, this.status, this.color, this.textColor, this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color ?? const Color(0xFFD5F0C1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status ?? 'Chưa tham gia',
        style: TextStyles.caption2
            .copyWith(color: textColor ?? Colors.black, fontSize: fontSize),
      ),
    );
  }
}
