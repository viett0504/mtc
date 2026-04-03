import 'package:flutter/material.dart';

class MonthPicker extends StatefulWidget {
  final DateTime? initDateTime;
  final Function(DateTime) onMonthChange;

  const MonthPicker(
      {super.key, this.initDateTime, required this.onMonthChange});

  @override
  State<MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<MonthPicker> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initDateTime ?? DateTime.now();
  }

  void _changeYear(int amount) {
    if (_selectedDate == null) return;
    setState(() {
      _selectedDate =
          DateTime(_selectedDate!.year + amount, _selectedDate!.month);
    });
    widget.onMonthChange(_selectedDate!);
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedDate == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final currentDate = _selectedDate!;
    const primaryColor = Color(0xFF8D2929);
    final borderColor = Colors.grey.shade400;

    return Column(
      children: [
        _buildYearSelector(currentDate),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.7,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: 12,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final month = index + 1;
              final isSelected = month == currentDate.month;

              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedDate = DateTime(currentDate.year, month);
                  });
                  widget.onMonthChange(_selectedDate!);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? primaryColor : borderColor,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Text(
                    'Tháng $month',
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? primaryColor : Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildYearSelector(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _changeYear(-1),
            icon: const Icon(Icons.chevron_left, size: 28),
            color: Colors.black54,
          ),
          Text(
            date.year.toString(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            onPressed: () => _changeYear(1),
            icon: const Icon(Icons.chevron_right, size: 28),
            color: Colors.black54,
          ),
        ],
      ),
    );
  }
}
