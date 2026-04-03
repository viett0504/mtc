import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:flutter/material.dart';

class CustomDateTimePicker extends StatefulWidget {
  final DateTime? minDate;
  final DateTime? maxDate;
  final int intervalMinute;
  final DateTime? initDate;
  final TimeOfDay? initTime;
  final Function(DateTime)? dateListener;
  final Function(TimeOfDay)? timeListener;

  const CustomDateTimePicker({
    super.key,
    this.minDate,
    this.maxDate,
    this.intervalMinute = 1,
    this.initDate,
    this.initTime,
    this.dateListener,
    this.timeListener,
  });

  @override
  State<CustomDateTimePicker> createState() => _CustomDateTimePickerState();
}

class _CustomDateTimePickerState extends State<CustomDateTimePicker> {
  late final DateTime _minDate;
  late final DateTime _maxDate;
  late final List<DateTime> _availableDates;
  late final List<TimeOfDay> _availableTimes;
  int _indexInitDate = 0;
  int _indexInitTime = 0;
  late final DateTime _initDate;
  late final TimeOfDay _initTime;
  late final FixedExtentScrollController _scrollControllerDate;
  late final FixedExtentScrollController _scrollControllerTime;
  late final Function() _scrollDateListener;
  late final Function() _scrollTimeListener;

  @override
  void initState() {
    super.initState();
    _prepareData();
    _scrollControllerDate = FixedExtentScrollController(
      initialItem: _indexInitDate,
    );
    _scrollControllerTime = FixedExtentScrollController(
      initialItem: _indexInitTime,
    );

    _scrollDateListener = () {
      final date = _availableDates[_scrollControllerDate.selectedItem];
      if (widget.dateListener != null) {
        widget.dateListener!(date);
      }
    };
    _scrollTimeListener = () {
      final time = _availableTimes[_scrollControllerTime.selectedItem];
      if (widget.timeListener != null) {
        widget.timeListener!(time);
      }
    };

    _scrollControllerDate.addListener(_scrollDateListener);
    _scrollControllerTime.addListener(_scrollTimeListener);
  }

  @override
  void dispose() {
    _scrollControllerDate.removeListener(_scrollDateListener);
    _scrollControllerTime.removeListener(_scrollTimeListener);
    super.dispose();
  }

  void _prepareData() {
    _minDate = widget.minDate ??
        DateTime.now().subtract(const Duration(days: 365 * 5));
    _maxDate =
        widget.maxDate ?? DateTime.now().add(const Duration(days: 365 * 5));
    if (_minDate.isAfter(_maxDate)) {
      throw ArgumentError('Ngày bắt đầu phải nhỏ hơn hoặc bằng ngày kết thúc');
    }
    _initDate = widget.initDate ?? DateTime.now();
    _initTime = widget.initTime ?? const TimeOfDay(hour: 0, minute: 0);
    int totalDays = _maxDate.difference(_minDate).inDays + 1;
    _availableDates = List.generate(totalDays, (index) {
      final date = _minDate.add(Duration(days: index));
      if (date.isSameDate(_initDate)) {
        _indexInitDate = index;
      }
      return date;
    });
    const intervalMinute = 15;
    _availableTimes = List.generate((24 * 60) ~/ intervalMinute, (index) {
      final totalMinutes = index * intervalMinute;
      final hour = totalMinutes ~/ 60;
      final minute = totalMinutes % 60;
      if (hour == _initTime.hour && minute == _initTime.minute) {
        _indexInitTime = index;
      }
      return TimeOfDay(hour: hour, minute: minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              Text('Ngày',
                  style:
                      TextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: Stack(
                  children: [
                    Align(
                      child: Container(
                        height: 40,
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                            color: const Color(0xFFE6F8F3),
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    ListWheelScrollView.useDelegate(
                        itemExtent: 30,
                        diameterRatio: 1.0,
                        useMagnifier: true,
                        magnification: 1.2,
                        physics: const FixedExtentScrollPhysics(),
                        controller: _scrollControllerDate,
                        overAndUnderCenterOpacity: 0.5,
                        childDelegate: ListWheelChildBuilderDelegate(
                            childCount: _availableDates.length,
                            builder: (_, index) {
                              final date = _availableDates[index];
                              return Center(
                                child: Text(
                                  date.isSameDate(DateTime.now())
                                      ? 'Hôm nay'
                                      : '${date.day}/${date.month}/${date.year}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              );
                            })),
                  ],
                ),
              )
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text('Giờ',
                  style:
                      TextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: Stack(
                  children: [
                    Align(
                      child: Container(
                        height: 40,
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                            color: const Color(0xFFE6F8F3),
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    ListWheelScrollView.useDelegate(
                        itemExtent: 30,
                        diameterRatio: 1.0,
                        useMagnifier: true,
                        magnification: 1.2,
                        overAndUnderCenterOpacity: 0.5,
                        physics: const FixedExtentScrollPhysics(),
                        controller: _scrollControllerTime,
                        childDelegate: ListWheelChildBuilderDelegate(
                            childCount: _availableTimes.length,
                            builder: (_, index) {
                              final time = _availableTimes[index];
                              return Center(
                                child: Text(
                                  time.format(context),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              );
                            })),
                  ],
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
