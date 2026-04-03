import 'dart:ui';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// ===== Vietnamese Date Picker =====
class VietnameseDatePicker extends StatefulWidget {
  final DateTime? initialDate;
  final DateTime? minDate;
  final DateTime? maxDate;

  const VietnameseDatePicker({
    super.key,
    this.initialDate,
    this.minDate,
    this.maxDate,
  });

  @override
  State<VietnameseDatePicker> createState() => _VietnameseDatePickerState();
}

class _VietnameseDatePickerState extends State<VietnameseDatePicker> {
  late DateTime selectedDate;
  late FixedExtentScrollController dayController;
  late FixedExtentScrollController monthController;
  late FixedExtentScrollController yearController;

  // Tên tháng tiếng Việt
  static const List<String> vietnameseMonths = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12',
  ];

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate ?? DateTime.now();

    final minYear = widget.minDate?.year ?? 1900;
    final maxYear = widget.maxDate?.year ?? 2100;

    dayController = FixedExtentScrollController(
      initialItem: selectedDate.day - 1,
    );
    monthController = FixedExtentScrollController(
      initialItem: selectedDate.month - 1,
    );
    yearController = FixedExtentScrollController(
      initialItem: selectedDate.year - minYear,
    );
  }

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    super.dispose();
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  void _updateDate({int? day, int? month, int? year}) {
    setState(() {
      final newYear = year ?? selectedDate.year;
      final newMonth = month ?? selectedDate.month;
      var newDay = day ?? selectedDate.day;

      // Đảm bảo ngày hợp lệ cho tháng mới
      final maxDays = _daysInMonth(newYear, newMonth);
      if (newDay > maxDays) {
        newDay = maxDays;
        dayController.jumpToItem(newDay - 1);
      }

      selectedDate = DateTime(newYear, newMonth, newDay);
    });
  }

  @override
  Widget build(BuildContext context) {
    final minYear = widget.minDate?.year ?? 1900;
    final maxYear = widget.maxDate?.year ?? 2100;
    final daysInCurrentMonth = _daysInMonth(selectedDate.year, selectedDate.month);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Chọn ngày',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1D2939),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF667085)),
                  onPressed: () => Get.back(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          // Date Picker Wheels
          SizedBox(
            height: 250,
            child: Stack(
              children: [
                // Selection indicator
                Center(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Wheels
                Row(
                  children: [
                    // Day picker
                    Expanded(
                      flex: 2,
                      child: _buildWheel(
                        controller: dayController,
                        itemCount: daysInCurrentMonth,
                        itemBuilder: (index) => 'Ngày ${index + 1}',
                        onSelectedItemChanged: (index) {
                          _updateDate(day: index + 1);
                        },
                      ),
                    ),

                    // Month picker
                    Expanded(
                      flex: 3,
                      child: _buildWheel(
                        controller: monthController,
                        itemCount: 12,
                        itemBuilder: (index) => vietnameseMonths[index],
                        onSelectedItemChanged: (index) {
                          _updateDate(month: index + 1);
                        },
                      ),
                    ),

                    // Year picker
                    Expanded(
                      flex: 2,
                      child: _buildWheel(
                        controller: yearController,
                        itemCount: maxYear - minYear + 1,
                        itemBuilder: (index) => '${minYear + index}',
                        onSelectedItemChanged: (index) {
                          _updateDate(year: minYear + index);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Selected date display
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Text(
              _formatVietnameseDate(selectedDate),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Get.back(),
                    child: const Text(
                      'Huỷ',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF667085),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Get.back(result: selectedDate);
                    },
                    child: const Text(
                      'Xác nhận',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildWheel({
    required FixedExtentScrollController controller,
    required int itemCount,
    required String Function(int) itemBuilder,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 50,
      perspective: 0.005,
      diameterRatio: 1.2,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onSelectedItemChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: itemCount,
        builder: (context, index) {
          return Center(
            child: Text(
              itemBuilder(index),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1D2939),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatVietnameseDate(DateTime date) {
    final weekdays = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];

    final weekday = weekdays[date.weekday - 1];
    final monthName = vietnameseMonths[date.month - 1];
    return '$weekday, ngày ${date.day} $monthName năm ${date.year}';
  }
}

// Helper function để show date picker
Future<DateTime?> showVietnameseDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? minDate,
  DateTime? maxDate,
}) async {
  return await showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => VietnameseDatePicker(
      initialDate: initialDate,
      minDate: minDate,
      maxDate: maxDate,
    ),
  );
}
