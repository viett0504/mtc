import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChartData {
  final String title;
  final double value;
  final double percentage;
  final Color color;

  ChartData({
    required this.title,
    required this.value,
    required this.percentage,
    required this.color,
  });
}

class GroupOverviewController extends GetxController {
  final currentViewIndex = 0.obs;
  final touchedIndex = (-1).obs;

  final selectedDate = DateTime.now().obs;

  void onDateChange(DateTime? newDate) {
    if (newDate != null) {
      selectedDate.value = newDate;
    }
  }

  final List<String> viewTitles = const [
    'Tổng doanh thu Thịnh Cường',
    'Tỷ trọng doanh thu Thịnh Cường',
    'Tỷ lệ hoàn thành DT từng khối',
  ];

  final List<ChartData> chartData = [
    ChartData(
        title: 'DT Vinfast Showroom',
        value: 12799,
        percentage: 45.57,
        color: const Color(0xFF8D2929)),
    ChartData(
        title: 'Vinfast DT XDV',
        value: 5600,
        percentage: 20.0,
        color: const Color(0xFFB55B5B)),
    ChartData(
        title: 'DT Xanh SM',
        value: 7800,
        percentage: 27.8,
        color: const Color(0xFFC98F8F)),
    ChartData(
        title: 'DT An Taxi',
        value: 1850,
        percentage: 6.63,
        color: const Color(0xFFE2C4C4)),
  ];

  final List<String> lineChartBottomTitles = const [
    'An Taxi',
    'VF XDV',
    'VF Shr',
    'Xanh SM',
    'VF trạm sạc',
  ];

  final List<FlSpot> lineChartSpots = const [
    FlSpot(0, 42),
    FlSpot(1, 3),
    FlSpot(2, 70),
    FlSpot(3, 13),
    FlSpot(4, 32),
  ];

  void toggleView() {
    currentViewIndex.value = (currentViewIndex.value + 1) % viewTitles.length;
    touchedIndex.value = -1;
  }
}
