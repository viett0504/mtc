import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TimeFilterWidget extends StatefulWidget {
  const TimeFilterWidget({super.key});

  @override
  State<TimeFilterWidget> createState() => _TimeFilterWidgetState();
}

class _TimeFilterWidgetState extends State<TimeFilterWidget> {
  String _selected = 'Toàn thời gian';
  DateTime? startDate;
  DateTime? endDate;

  final List<String> options = [
    'Toàn thời gian',
    'Tháng này',
    'Tháng trước',
    'Quý này',
    'Quý trước',
    'Năm nay',
    'Năm trước',
    'Tùy chỉnh',
  ];

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart ? startDate ?? now : endDate ?? now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
          if (endDate != null && picked.isAfter(endDate!)) endDate = picked;
        } else {
          endDate = picked;
          if (startDate != null && picked.isBefore(startDate!)) startDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chọn ngày';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              )),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(date),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text('Thời gian',
            style: TextStyles.title),
        ...options.map((option) {
          final isCustom = option == 'Tùy chỉnh';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RadioListTile<String>(
                value: option,
                groupValue: _selected,
                onChanged: (value) {
                  setState(() {
                    _selected = value!;
                  });
                },
                activeColor: const Color(0xFF8D2929),
                contentPadding: EdgeInsets.zero,
                dense: true,
                visualDensity: const VisualDensity(vertical: -4),
                title: Text(
                  option,
                  style: TextStyles.caption2.copyWith(color: _selected == option
                      ? const Color(0xFF8D2929)
                      : Colors.black,
                    fontWeight: _selected == option
                        ? FontWeight.bold
                        : FontWeight.normal,)
                ),
              ),
              if (isCustom && _selected == option)
                Padding(
                  padding: const EdgeInsets.only(left: 6.0, right: 16),
                  child: Row(
                    children: [
                      _buildDateField(
                        label: 'Từ ngày',
                        date: startDate,
                        onTap: () => _pickDate(isStart: true),
                      ),
                      const SizedBox(width: 10),
                      _buildDateField(
                        label: 'Đến ngày',
                        date: endDate,
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ],
                  ),
                ),
            ],
          );
        }).toList(),
      ],
    );
  }
}
