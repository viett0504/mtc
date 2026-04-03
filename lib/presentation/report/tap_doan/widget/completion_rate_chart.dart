import 'package:base_getx/presentation/report/tap_doan/group_overview_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompletionRateChart extends StatelessWidget {
  const CompletionRateChart({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GroupOverviewController>();
    const chartColor = Color(0xFF8D2929);

    return SizedBox(
      height: 300,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: controller.lineChartSpots,
              isCurved: false,
              color: chartColor,
              barWidth: 2.5,
              belowBarData: BarAreaData(show: false),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 5,
                    color: chartColor,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              // tooltipDecoration: BoxDecoration(color: Colors.transparent),
              tooltipRoundedRadius: 8,
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  return LineTooltipItem(
                    '${barSpot.y.toInt()}%',
                    const TextStyle(
                      color: chartColor,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: _leftTitleWidgets()),
            bottomTitles:
                AxisTitles(sideTitles: _bottomTitleWidgets(controller)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: Color(0xFFE0E0E0),
                strokeWidth: 1,
                dashArray: [5, 5],
              );
            },
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          minY: 0,
          maxY: 100,
        ),
      ),
    );
  }

  SideTitles _bottomTitleWidgets(GroupOverviewController controller) {
    return SideTitles(
      showTitles: true,
      reservedSize: 30,
      interval: 1,
      getTitlesWidget: (value, meta) {
        if (value.toInt() >= controller.lineChartBottomTitles.length) {
          return const Text('');
        }
        return SideTitleWidget(
          axisSide: meta.axisSide,
          space: 6.0,
          child: Text(
            controller.lineChartBottomTitles[value.toInt()],
            style: const TextStyle(
              color: Color(0xFF68737D),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        );
      },
    );
  }

  SideTitles _leftTitleWidgets() {
    return SideTitles(
      showTitles: true,
      reservedSize: 30,
      interval: 20,
      getTitlesWidget: (value, meta) {
        return Text(
          '${value.toInt()}',
          overflow: TextOverflow.visible,
          style: const TextStyle(
            color: Color(0xFF68737D),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          textAlign: TextAlign.left,
        );
      },
    );
  }
}
