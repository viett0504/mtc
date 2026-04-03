import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_date_data.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_response.dart';
import 'package:base_getx/presentation/time_keeping/widgets/attendance_day_card.dart';
import 'package:base_getx/presentation/time_keeping/widgets/hour_calendar.dart';
import 'package:base_getx/utils/widgets/table_calendar.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class MyCalendar extends StatefulWidget {
  final AttendanceResponse? attendanceResponse;
  final DateTime focusDate;
  final Function(DateTime) onPageChange;

  const MyCalendar({
    super.key,
    required this.attendanceResponse,
    required this.focusDate,
    required this.onPageChange,
  });

  @override
  State<MyCalendar> createState() => _MyCalendarState();
}

class _MyCalendarState extends State<MyCalendar> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final Map<String, AttendanceDateModel?> _dataCache = {};
  DateTime? _selectedDate;

  AttendanceDateModel? findDateItem(DateTime date) {
    final key =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    if (_dataCache.containsKey(key)) {
      return _dataCache[key];
    }

    final data = widget.attendanceResponse?.result[key];
    _dataCache[key] = data;
    return data;
  }

  Widget _buildDateCell(BuildContext context, DateTime date) {
    final dateData = findDateItem(date);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final isSunday = date.weekday == DateTime.sunday;
    final isToday = dateOnly.isAtSameMomentAs(today);
    final isFutureDate = dateOnly.isAfter(today);
    final isSelected = _selectedDate != null &&
        DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day).isAtSameMomentAs(dateOnly);

    final workShift = dateData?.work.firstOrNull;
    final colorHex = workShift?.color;
    final hasActualWorkData = workShift != null && workShift.isWorkingDay == true;

    Color backgroundColor = Colors.white;
    Color textColor = AppColors.darkText;
    double opacity = 1.0;
    Widget? badge;

    if (isSunday && !hasActualWorkData) {
      backgroundColor = Colors.grey.shade300;
      textColor = Colors.grey.shade700;
      opacity = isFutureDate ? 0.6 : 1.0;
    } else if (isFutureDate) {
      backgroundColor = Colors.white;
      opacity = 0.6;
    } else {
      if (colorHex != null && colorHex.length == 7) {
        backgroundColor = Color(int.parse('0xFF${colorHex.substring(1)}'));
        if (colorHex.toLowerCase() == '#f51818' || _isColorDark(backgroundColor)) {
          textColor = Colors.white;
        }

        // Thêm badge cho các trạng thái đặc biệt
        // if (colorHex.toLowerCase() == '#18f531') {
        //   badge = _buildBadge(Icons.check_circle, Colors.white);
        // } else if (colorHex.toLowerCase() == '#f51818') {
        //   badge = _buildBadge(Icons.error, Colors.white);
        // }
      } else {
        backgroundColor = Colors.white;
      }
      opacity = 1.0;
    }

    return InkWell(
      onTap: () {
        if (dateData != null) {
          setState(() {
            _selectedDate = date;
          });
          _showDetailDialog(context, date);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: opacity,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: backgroundColor,
            border: isSelected
                ? Border.all(color: Colors.blue.shade600, width: 2.5)
                : (backgroundColor == Colors.white || (isSunday && !hasActualWorkData))
                    ? Border.all(color: Colors.grey.shade300, width: 1)
                    : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.blue.shade300,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : (backgroundColor != Colors.white && !(isSunday && !hasActualWorkData))
                    ? [
                        BoxShadow(
                          color: backgroundColor.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  date.day.toString(),
                  style: TextStyles.caption.copyWith(
                    color: textColor,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    fontSize: isToday ? 16 : 14,
                  ),
                ),
              ),
              if (isToday)
                Positioned(
                  bottom: 2,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: textColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

//   Widget _buildBadge(IconData icon, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(2),
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.2),
//         shape: BoxShape.circle,
//       ),
//       child: Icon(
//         icon,
//         size: 10,
//         color: color,
//       ),
//     );
//   }

  bool _isColorDark(Color color) {
    final luminance = (0.299 * color.red + 0.587 * color.green + 0.114 * color.blue) / 255;
    return luminance < 0.5;
  }

  Future<void> _showDetailDialog(BuildContext context, DateTime date) async {
    if (!mounted) return;

    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 8,
          child: Container(
            constraints: const BoxConstraints(
              maxHeight: 700,
            ),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header với hiệu ứng gradient
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.darkBackground.withOpacity(0.5), AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_month,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Chi tiết chấm công',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('EEEE, dd/MM/yyyy', 'vi_VN').format(date),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _selectedDate = null;
                          });
                          Navigator.of(dialogContext).pop();
                        },
                        icon: const Icon(Icons.close, color: Colors.white),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        splashRadius: 20,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Nội dung chi tiết với scroll
                Flexible(
                  child: SingleChildScrollView(
                    child: AttendanceDayCard(
                      date: date,
                      dateModel: findDateItem(date)!,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).then((_) {
      // Reset selected date khi đóng dialog
      if (mounted) {
        setState(() {
          _selectedDate = null;
        });
      }
    });
  }

  Widget _buildColorHeader() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey.shade50, Colors.grey.shade100],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary.withValues(alpha: .5), size: 20),
                const SizedBox(width: 8),
                Text(
                  'Chú thích',
                  style: TextStyles.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _legendItem(
                        color: const Color(0xFF18F531),
                        label: 'Đã chấm công',
                        icon: Icons.check_circle,
                      ),
                      const SizedBox(height: 10),
                      _legendItem(
                        color: Colors.white,
                        label: 'Chưa chấm công',
                        icon: Icons.radio_button_unchecked,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _legendItem(
                        color: const Color(0xFFF51818),
                        label: 'Lỗi chấm công',
                        icon: Icons.error,
                      ),
                      const SizedBox(height: 10),
                      _legendItem(
                        color: const Color(0xFFE3E3E3),
                        label: 'Ngày nghỉ',
                        icon: Icons.weekend,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _legendItem({
    required Color color,
    required String label,
    required IconData icon,
  }) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              border: color == Colors.white ? Border.all(color: Colors.grey.shade400, width: 1.5) : null,
              borderRadius: BorderRadius.circular(6),
              boxShadow: color != Colors.white
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          //   Icon(icon, size: 14, color: Colors.grey.shade700),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyles.caption.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );

  @override
  void didUpdateWidget(MyCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attendanceResponse != widget.attendanceResponse) {
      _dataCache.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
          child: _buildColorHeader(),
        ),
        const SizedBox(height: 8),
        CustomCalendar(
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, date, _) => _buildDateCell(context, date),
            todayBuilder: (context, date, _) => _buildDateCell(context, date),
            outsideBuilder: (context, date, _) => _buildDateCell(context, date),
          ),
          focusedDay: widget.focusDate,
          onPageChanged: widget.onPageChange,
        ),
        const SizedBox(height: 16),
        // const HourCalendar(),
      ],
    );
  }
}
