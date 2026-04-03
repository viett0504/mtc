import 'dart:math';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/asset_report/expense_report/expense_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BuildBarChart extends StatefulWidget {
  final List<Map<String, dynamic>> chartData;
  final String title;
  final double? maxY;

  const BuildBarChart({
    super.key,
    required this.chartData,
    required this.title,
    this.maxY,
  });

  @override
  State<BuildBarChart> createState() => _BuildBarChartState();
}

class _BuildBarChartState extends State<BuildBarChart> {

  int? _touchedIndex;

  double get _calculatedMaxY {
    if (widget.chartData.isEmpty) return 10;
    final maxVal = widget.chartData
        .map((e) => (e['value'] ?? 0) as num)
        .fold<num>(0, (a, b) => a > b ? a : b);
    return ((maxVal * 1.2).ceil()).toDouble();
  }

  double _calculateInterval(double maxY) {
    final result = (maxY / 4).ceilToDouble();
    return result == 0 ? 1 : result;
  }

  String _formatNumber(int value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(1)}b';
    } else if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}m';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    } else {
      return value.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxY = widget.maxY ?? _calculatedMaxY;
    final interval = _calculateInterval(maxY);

    return Container(
      padding: const EdgeInsets.all(12),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: TextStyles.caption2.copyWith(color: const Color(0xFF737373)),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width - 60,
                maxWidth: max(widget.chartData.length * 60.0, MediaQuery.of(context).size.width - 60),
              ),
              child: SizedBox(
                height: 250,
                child: (widget.chartData.isEmpty ||
                    widget.chartData.every((e) => (e["value"] ?? 0) == 0))
                    ? Center(
                  child: Text(
                    "Không có dữ liệu",
                    style: TextStyles.caption2.copyWith(),
                  ),
                )
                    : BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchCallback: (FlTouchEvent event, BarTouchResponse? response) {
                        if (response == null || response.spot == null) {
                          setState(() => _touchedIndex = null);
                          return;
                        }

                        if (event is FlTapUpEvent) {
                          setState(() {
                            _touchedIndex = response.spot!.touchedBarGroupIndex;
                          });
                        }
                      },
                      touchTooltipData: BarTouchTooltipData(
                        tooltipPadding: const EdgeInsets.symmetric(horizontal: 10, vertical:5),
                        tooltipMargin: 12,
                        tooltipRoundedRadius: 6,
                        getTooltipColor: (_) => AppColors.primary,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final value = rod.toY.toInt();
                          final formatted = value.toString().replaceAllMapped(
                            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                                (m) => '${m[1]},',
                          );
                          return BarTooltipItem(
                            formatted,
                            TextStyle(
                              color: Colors.white,
                              fontSize: TextStyles.caption2.fontSize,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 45,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < widget.chartData.length) {
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                space: 6,
                                child: SizedBox(
                                  width: 80,
                                  child: Text(
                                    widget.chartData[index]["name"],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyles.caption2.copyWith(fontSize: 12),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          interval: interval == 0 ? 1 : interval,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              _formatNumber(value.toInt()),
                              style: TextStyles.caption2,
                            );
                          },
                        ),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize:30,
                          getTitlesWidget: (value, meta) =>  const SizedBox.shrink(),
                        ),),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawHorizontalLine: true,
                      drawVerticalLine: false,
                      horizontalInterval: (interval * 1.3),
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey.withOpacity(0.3),
                        strokeWidth: 0.8,
                        dashArray: [5, 5],
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: const Border(
                        bottom: BorderSide(color: Colors.grey, width: 1.35),
                        left: BorderSide.none,
                        right: BorderSide.none,
                        top: BorderSide.none,
                      ),
                    ),
                    barGroups: widget.chartData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      final isTouched = index == _touchedIndex;
                      final value = (data["value"] ?? 0).toDouble();

                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: value,
                            color: isTouched
                                ? AppColors.primary
                                : AppColors.primary.withOpacity(0.3),
                            width: 20,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ],
                        showingTooltipIndicators: isTouched ? [0] : [],
                      );
                    }).toList(),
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
