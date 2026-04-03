import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final String hintText;
  final ValueChanged<DateTime?> onDateChanged;

  const DatePickerField({
    Key? key,
    required this.label,
    required this.date,
    required this.hintText,
    required this.onDateChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (selectedDate != null) {
              onDateChanged(selectedDate);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date != null
                      ? '${date!.day}/${date!.month}/${date!.year}'
                      : hintText,
                  style: TextStyles.caption.copyWith(
                    color: date != null ? Colors.black : Colors.grey,
                  ),
                ),
                const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF8e2729),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
