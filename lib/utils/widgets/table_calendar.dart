import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CustomCalendar extends StatelessWidget {
  final DateTime? focusedDay;
  final DateTime? firstDay;
  final DateTime? lastDay;
  final CalendarFormat calendarFormat;
  final StartingDayOfWeek startingDayOfWeek;
  final List<CalendarFormat>? availableCalendarFormats;
  final bool sixWeekMonthsEnforced;
  final bool shouldFillViewport;
  final HeaderStyle? headerStyle;
  final DaysOfWeekStyle? daysOfWeekStyle;
  final CalendarStyle? calendarStyle;
  final Function(DateTime, DateTime)? onDaySelected;
  final Function(DateTime)? onPageChanged;
  final Function(DateTime?, DateTime?, DateTime)? onRangeSelected;
  final Function(CalendarFormat)? onFormatChanged;
  final RangeSelectionMode rangeSelectionMode;
  final DateTime? selectedDay;
  final DateTime? rangeStartDay;
  final DateTime? rangeEndDay;
  final CalendarBuilders calendarBuilders;
  final String? locale;
  final double rowHeight;
  final double daysOfWeekHeight;
  final bool availableGestures;
  final bool availableSwipeDirection;
  final bool enableSwipeToNavigate;
  final bool enableDayLongPress;
  final bool enableDayTap;
  final bool enablePageJumping;
  final bool enableMultipleSelectedDays;
  final List<DateTime>? selectedDays;

  const CustomCalendar({
    super.key,
    this.focusedDay,
    this.firstDay,
    this.lastDay,
    this.calendarFormat = CalendarFormat.month,
    this.startingDayOfWeek = StartingDayOfWeek.monday,
    this.availableCalendarFormats,
    this.sixWeekMonthsEnforced = false,
    this.shouldFillViewport = false,
    this.headerStyle,
    this.daysOfWeekStyle,
    this.calendarStyle,
    this.onDaySelected,
    this.onPageChanged,
    this.onRangeSelected,
    this.onFormatChanged,
    this.rangeSelectionMode = RangeSelectionMode.toggledOff,
    this.selectedDay,
    this.rangeStartDay,
    this.rangeEndDay,
    required this.calendarBuilders,
    this.locale,
    this.rowHeight = 52.0,
    this.daysOfWeekHeight = 24.0,
    this.availableGestures = true,
    this.availableSwipeDirection = true,
    this.enableSwipeToNavigate = true,
    this.enableDayLongPress = false,
    this.enableDayTap = true,
    this.enablePageJumping = false,
    this.enableMultipleSelectedDays = false,
    this.selectedDays,
  });

  @override
  Widget build(BuildContext context) {
    return TableCalendar(
      firstDay: firstDay ?? DateTime.utc(2000, 1, 1),
      lastDay: lastDay ?? DateTime.utc(2100, 1, 1),
      focusedDay: focusedDay ?? DateTime.now(),
      locale: 'vi_VN',
      calendarFormat: calendarFormat,
      startingDayOfWeek: startingDayOfWeek,
      availableCalendarFormats: const {
        CalendarFormat.month: 'Month',
        CalendarFormat.week: 'Week',
      },
      sixWeekMonthsEnforced: sixWeekMonthsEnforced,
      shouldFillViewport: shouldFillViewport,
      headerStyle: headerStyle ??
          HeaderStyle(
            headerMargin: const EdgeInsets.only(bottom: 8),
            formatButtonShowsNext: false,
            formatButtonVisible: false,
            titleCentered: true,
            titleTextFormatter: (date, locale) =>
                'Tháng ${date.month}/${date.year}',
            titleTextStyle: TextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.divider,
                  width: 1,
                ),
              ),
            ),
            leftChevronIcon: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              padding: const EdgeInsets.all(10),
              child: const Icon(
                Icons.chevron_left,
                color: Colors.black,
              ),
            ),
            rightChevronIcon: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              padding: const EdgeInsets.all(10),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.black,
              ),
            ),
          ),
      daysOfWeekStyle: daysOfWeekStyle ??
          DaysOfWeekStyle(
            weekdayStyle: TextStyles.caption.copyWith(
              color: AppColors.grayText,
              fontWeight: FontWeight.w600,
            ),
            weekendStyle: TextStyles.caption.copyWith(
              color: AppColors.grayText,
              fontWeight: FontWeight.w600,
            ),
          ),
      calendarStyle: calendarStyle ?? const CalendarStyle(),
      onDaySelected: onDaySelected,
      onPageChanged: onPageChanged,
      onRangeSelected: onRangeSelected,
      onFormatChanged: onFormatChanged,
      rangeSelectionMode: rangeSelectionMode,
      selectedDayPredicate: (day) => selectedDays?.contains(day) ?? false,
      rangeStartDay: rangeStartDay,
      rangeEndDay: rangeEndDay,
      calendarBuilders: calendarBuilders,
      rowHeight: rowHeight,
      daysOfWeekHeight: daysOfWeekHeight,
      availableGestures:
          availableGestures ? AvailableGestures.all : AvailableGestures.none,
    );
  }
}
