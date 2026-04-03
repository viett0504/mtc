import 'dart:async';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class HourCalendar extends StatefulWidget {
  const HourCalendar({super.key});

  @override
  State<HourCalendar> createState() => _HourCalendarState();
}

class _HourCalendarState extends State<HourCalendar> {
  late Timer _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Widget _buildTimeBlock(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        value,
        style: TextStyles.heading1.copyWith(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildSeparator() {
    // Hiển thị dấu : khi giây chẵn, ẩn khi giây lẻ
    bool showSeparator = _currentTime.second % 2 == 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: Opacity(
        opacity: showSeparator ? 1.0 : 0.0,
        child: Text(
          ':',
          style: TextStyles.heading1.copyWith(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
            height: 1.0,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildTimeBlock(_currentTime.hour.toString().padLeft(2, '0')),
          _buildSeparator(),
          _buildTimeBlock(_currentTime.minute.toString().padLeft(2, '0')),
        ],
      ),
    );
  }
}
