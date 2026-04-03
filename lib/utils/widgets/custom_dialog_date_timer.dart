import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/table_calendar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';

class DateRangeResult {
  final DateTime startDate;
  final DateTime endDate;

  DateRangeResult({
    required this.startDate,
    required this.endDate,
  });
}

class CustomDialogDateTimer {
  static Future<DateRangeResult?> showDateRangePickerDialog(
    BuildContext context, {
    String title = 'Chọn khoảng thời gian',
    DateTime? initialStartDate,
    DateTime? initialEndDate,
    DateTime? firstDate,
    DateTime? lastDate,
    bool haveCancelBtn = true,
  }) {
    return showModalBottomSheet<DateRangeResult?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(16),
          topLeft: Radius.circular(16),
        ),
      ),
      isScrollControlled: true,
      builder: (_) => _DateRangePickerContent(
        title: title,
        initialStartDate: initialStartDate,
        initialEndDate: initialEndDate,
        firstDate: firstDate,
        lastDate: lastDate,
        haveCancelBtn: haveCancelBtn,
      ),
    );
  }

  static Future<DateTime?> showDatePickerDialog(
    BuildContext context, {
    String title = '',
    DateTime? initialDate,
    DateTime? lastDate,
    DateTime? firstDate,
    bool haveCancelBtn = true,
  }) =>
      showModalBottomSheet<DateTime?>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(16),
            topLeft: Radius.circular(16),
          ),
        ),
        isScrollControlled: true,
        builder: (_) {
          DateTime? selectedDate = initialDate ?? DateTime.now();
          return Wrap(
            children: [
              if (title.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: 1,
                  color: AppColors.border,
                ),
              ],
              StatefulBuilder(
                builder: (context, stateSetter) {
                  return CustomCalendar(
                    firstDay: firstDate ?? DateTime(2000),
                    lastDay: lastDate ?? DateTime(2100),
                    selectedDay: selectedDate,
                    focusedDay: selectedDate ?? DateTime.now(),
                    onDaySelected: (select, focus) {
                      stateSetter(() {
                        selectedDate = select;
                      });
                    },
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (_, date, event) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: (selectedDate?.isSameDate(date) ?? false) ? AppColors.primary : null,
                          ),
                          child: Text(
                            date.day.toString(),
                            style: TextStyles.caption.copyWith(
                              color: (selectedDate?.isSameDate(date) ?? false) ? Colors.white : AppColors.darkText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      todayBuilder: (_, today, focusedDay) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primary),
                            color: (selectedDate?.isSameDate(today) ?? false) ? AppColors.primary : null,
                          ),
                          child: Text(
                            today.day.toString(),
                            style: TextStyles.caption.copyWith(
                              color: (selectedDate?.isSameDate(today) ?? false) ? Colors.white : AppColors.darkText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              Container(
                width: double.infinity,
                height: 1,
                color: AppColors.border,
              ),
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    if (haveCancelBtn) ...[
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.redError),
                          ),
                          onPressed: () => Get.back(),
                          child: const Text('Huỷ'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Get.back(result: selectedDate),
                        child: const Text('Xác nhận'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
}

class _DateRangePickerContent extends StatefulWidget {
  final String title;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool haveCancelBtn;

  const _DateRangePickerContent({
    required this.title,
    this.initialStartDate,
    this.initialEndDate,
    this.firstDate,
    this.lastDate,
    required this.haveCancelBtn,
  });

  @override
  State<_DateRangePickerContent> createState() => _DateRangePickerContentState();
}

class _DateRangePickerContentState extends State<_DateRangePickerContent> {
  DateTime? _startDate;
  DateTime? _endDate;
  DateTime _focusedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
    _focusedDay = widget.initialStartDate ?? DateTime.now();
  }

  void _onDaySelected(DateTime selectedDay) {
    setState(() {
      if (_startDate == null) {
        _startDate = selectedDay;
        _endDate = null;
      } else if (_endDate == null) {
        if (selectedDay.isBefore(_startDate!)) {
          _endDate = _startDate;
          _startDate = selectedDay;
        } else {
          // Cho phép chọn cùng một ngày
          _endDate = selectedDay;
        }
      } else {
        _startDate = selectedDay;
        _endDate = null;
      }
    });
  }

  bool _isInRange(DateTime date) {
    if (_startDate == null || _endDate == null) return false;
    // Kiểm tra ngày có nằm GIỮA start và end (không bao gồm start và end)
    return date.isAfter(_startDate!) && date.isBefore(_endDate!);
  }

  bool _isRangeStart(DateTime date) {
    return _startDate?.isSameDate(date) ?? false;
  }

  bool _isRangeEnd(DateTime date) {
    return _endDate?.isSameDate(date) ?? false;
  }

  String _getRangeText() {
    if (_startDate == null) return 'Chọn ngày bắt đầu';
    if (_endDate == null) return 'Chọn ngày kết thúc';

    final days = _endDate!.difference(_startDate!).inDays + 1;
    return '${_formatDate(_startDate!)} - ${_formatDate(_endDate!)} ($days ngày)';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: TextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close_rounded),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),

        // Range Display
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.date_range,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _getRangeText(),
                  style: TextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (_startDate != null)
                InkWell(
                  onTap: () {
                    setState(() {
                      _startDate = null;
                      _endDate = null;
                    });
                  },
                  child: const Icon(
                    Icons.clear,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),

        Container(
          width: double.infinity,
          height: 1,
          color: AppColors.border,
        ),

        // Calendar
        CustomCalendar(
          firstDay: widget.firstDate ?? DateTime(2000),
          lastDay: widget.lastDate ?? DateTime(2100),
          focusedDay: _focusedDay,
          onDaySelected: (selected, focused) {
            _onDaySelected(selected);
          },
          onPageChanged: (focusedDay) {
            setState(() {
              _focusedDay = focusedDay;
            });
          },
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, date, _) {
              return _buildDateCell(date);
            },
            todayBuilder: (context, date, _) {
              return _buildDateCell(date, isToday: true);
            },
            outsideBuilder: (context, date, _) {
              return _buildDateCell(date, isOutside: true);
            },
          ),
        ),

        Container(
          width: double.infinity,
          height: 1,
          color: AppColors.border,
        ),

        // Buttons
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              if (widget.haveCancelBtn) ...[
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.redError),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => Get.back(),
                    child: const Text('Huỷ'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: (_startDate != null && _endDate != null)
                      ? () {
                          Get.back(
                            result: DateRangeResult(
                              startDate: _startDate!,
                              endDate: _endDate!,
                            ),
                          );
                        }
                      : null,
                  child: const Text('Xác nhận'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateCell(DateTime date, {bool isToday = false, bool isOutside = false}) {
    final isStart = _isRangeStart(date);
    final isEnd = _isRangeEnd(date);
    final inRange = _isInRange(date);

    // Kiểm tra lại ngày hiện tại để chắc chắn
    final now = DateTime.now();
    final isTodayDate = date.year == now.year && date.month == now.month && date.day == now.day;

    return Container(
      margin: EdgeInsets.zero,
      child: Stack(
        children: [
          // Background layer - full width cho range
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  // Nửa trái
                  Expanded(
                    child: Container(
                      color: (inRange && !isStart) || (isEnd && !isStart)
                          ? AppColors.primary.withOpacity(0.2)
                          : Colors.transparent,
                    ),
                  ),
                  // Nửa phải
                  Expanded(
                    child: Container(
                      color: (inRange && !isEnd) || (isStart && !isEnd)
                          ? AppColors.primary.withOpacity(0.2)
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Date number với circle
          Center(
            child: InkWell(
              onTap: isOutside ? null : () => _onDaySelected(date),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isStart || isEnd) ? AppColors.primary : Colors.transparent,
                  border: (isTodayDate && !isStart && !isEnd) ? Border.all(color: AppColors.primary, width: 2) : null,
                ),
                child: Text(
                  date.day.toString(),
                  style: TextStyles.caption.copyWith(
                    color: (isStart || isEnd)
                        ? Colors.white
                        : isOutside
                            ? Colors.grey.shade400
                            : AppColors.darkText,
                    fontWeight: (isStart || isEnd) ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Extension helper
extension DateTimeExtension on DateTime {
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
