import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PaymentDatePicker extends StatelessWidget {
  final String? label;
  final DateTime? date;
  final VoidCallback onTap;
  final bool isRequired;

  const PaymentDatePicker(
      {super.key, required this.label, required this.date, required this.onTap, required this.isRequired});

  @override
  Widget build(BuildContext context) {
    final displayDate =
        date != null ? DateFormat('dd/MM/yyyy').format(date!) : 'Chọn ngày';
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: label,
                style: TextStyles.caption2.copyWith(color: Colors.black),
              ),
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
        ),
        SizedBox(height: 5),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                border: Border.all(color: const Color(0xFFEBEBEB))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(displayDate,style: TextStyles.bodyText,),
              Icon(Icons.calendar_month_outlined,color: Color(0xFF8D2929),)],
            ),
          ),
        )
      ],
    );
  }
}
