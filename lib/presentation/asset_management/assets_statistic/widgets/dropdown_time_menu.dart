import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/dialog.dart';

class DropDownTime extends StatefulWidget {
  final Function(DateTime?, DateTime?) onChanged;

  const DropDownTime({super.key, required this.onChanged});

  @override
  State<DropDownTime> createState() => _DropDownTimeState();
}

class _DropDownTimeState extends State<DropDownTime> {
  String? selectedOption = 'Tất cả';
  final List<String> options = [
    'Tất cả',
    'Hôm nay',
    'Hôm qua',
    '7 ngày qua',
    '30 ngày qua',
    'Tháng này',
    'Tháng trước',
    'Phạm vi tùy chỉnh',
  ];

  DateTime? startDate;
  DateTime? endDate;

  Future<void> _selectCustomDateRange() async {
    final start = await CustomDialog.showDatePickerDialog(
      context,
      title: 'Chọn ngày bắt đầu',
      initialDate: DateTime.now().subtract(const Duration(days: 7)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (start == null) return;

    final end = await CustomDialog.showDatePickerDialog(
      context,
      title: 'Chọn ngày kết thúc',
      initialDate: start,
      firstDate: start,
      lastDate: DateTime(2100),
    );

    if (end == null) return;

    setState(() {
      startDate = start;
      endDate = end;
    });

    widget.onChanged(start, end);
  }

  String _formatDateRange(DateTime start, DateTime end) {
    return 'Từ ${DateFormat('dd/MM/yyyy').format(start)} đến ${DateFormat('dd/MM/yyyy').format(end)}';
  }

  @override
  Widget build(BuildContext context) {
    String displayText = selectedOption ?? '';
    if (selectedOption == 'Phạm vi tùy chỉnh' && startDate != null && endDate != null) {
      displayText = _formatDateRange(startDate!, endDate!);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thời gian',
          style: TextStyles.caption2.copyWith(),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: selectedOption,
            selectedItemBuilder: (context) {
              return options.map((item) {
                String text = (item == 'Phạm vi tùy chỉnh' && startDate != null && endDate != null)
                    ? _formatDateRange(startDate!, endDate!)
                    : item;
                return DropdownMenuItem(
                  value: item,
                  child: Text(text, style: TextStyles.caption2.copyWith()),
                );
              }).toList();
            },
            items: options.map((String value) {
              bool isSelected = value == selectedOption;
              return DropdownMenuItem<String>(
                value: value,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFEE2E2) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    value,
                    style: TextStyles.caption2.copyWith(
                      color: isSelected ? const Color(0xFF8D2929) : const Color(0xFF0D1017),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) async {
              if (value == null) return;
              setState(() {
                selectedOption = value;
              });

              DateTime now = DateTime.now();
              DateTime todayStart = DateTime(now.year, now.month, now.day);
              DateTime todayEnd = now; // thời điểm hiện tại

              switch (value) {
                case 'Tất cả':
                  startDate = null;
                  endDate = null;
                  break;

                case 'Hôm nay':
                  startDate = todayStart;
                  endDate = todayEnd;
                  break;

                case 'Hôm qua':
                  startDate = todayStart.subtract(const Duration(days: 1));
                  endDate = todayStart.subtract(const Duration(seconds: 1));
                  break;

                case '7 ngày qua':
                  startDate = todayStart.subtract(const Duration(days: 6));
                  endDate = todayEnd;
                  break;

                case '30 ngày qua':
                  startDate = todayStart.subtract(const Duration(days: 29));
                  endDate = todayEnd;
                  break;

                case 'Tháng này':
                  startDate = DateTime(now.year, now.month, 1);
                  endDate = todayEnd;
                  break;

                case 'Tháng trước':
                  DateTime firstDayPrevMonth = DateTime(now.year, now.month - 1, 1);
                  DateTime lastDayPrevMonth = DateTime(now.year, now.month, 0, 23, 59, 59);
                  startDate = firstDayPrevMonth;
                  endDate = lastDayPrevMonth;
                  break;

                case 'Phạm vi tùy chỉnh':
                  await _selectCustomDateRange();
                  return;
              }

              widget.onChanged(startDate, endDate);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.transparent),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            icon: const Icon(Icons.arrow_drop_down),
          ),
        ),
      ],
    );
  }
}
