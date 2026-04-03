import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UptimeChart extends StatelessWidget {
  final List<Map<String, dynamic>> uptimeHistory;
  final String unit;

  const UptimeChart({
    super.key,
    required this.uptimeHistory,
    this.unit = 'giờ',
  });

  @override
  Widget build(BuildContext context) {
    final sortedHistory = List<Map<String, dynamic>>.from(uptimeHistory);
    try {
      sortedHistory.sort((a, b) =>
          DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])));
    } catch (e) {
      debugPrint('Lỗi phân tích ngày: $e');
    }

    final displayHistory = sortedHistory.take(5).toList().reversed.toList();

    if (displayHistory.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(16.0),
        height: 250,
        alignment: Alignment.center,
        child: const Text(
          'Không có dữ liệu để hiển thị',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final allUptimes = displayHistory
        .map((data) => max(0.0,
            double.tryParse(data['uptime'].replaceAll(' $unit', '')) ?? 0.0))
        .toList();

    allUptimes.sort();

    final double maxUptime = allUptimes.isNotEmpty ? allUptimes.last : 0.0;
    final double secondMaxUptime =
        allUptimes.length > 1 ? allUptimes[allUptimes.length - 2] : maxUptime;
    const outlierThreshold = 5.0;

    double effectiveMaxUptime = maxUptime;
    if (maxUptime > secondMaxUptime * outlierThreshold && secondMaxUptime > 0) {
      effectiveMaxUptime = secondMaxUptime;
    }

    final double maxY =
        (effectiveMaxUptime < 8) ? 10.0 : effectiveMaxUptime * 1.2;

    final List<FlSpot> chartSpots = displayHistory.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      final uptime = max(
          0.0, double.tryParse(data['uptime'].replaceAll(' $unit', '')) ?? 0.0);
      return FlSpot(index.toDouble(), min(uptime, maxY));
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: SizedBox(
        height: 250,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              drawHorizontalLine: true,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.grey.shade300,
                  strokeWidth: 1,
                  dashArray: const [3, 5],
                );
              },
            ),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < displayHistory.length) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 12,
                        child: Text(
                          _formatDate(displayHistory[index]['date']),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        // child: Transform.rotate(
                        //   angle: -pi / 4,
                        // ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 35,
                  getTitlesWidget: (value, meta) {
                    if (value == meta.max) {
                      return const Text('');
                    }
                    return SizedBox(
                      height: 20,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${value.toInt()}',
                          style: const TextStyle(
                            fontSize: 10,
                            overflow: TextOverflow.ellipsis,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    );
                  },
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: displayHistory.isNotEmpty ? displayHistory.length - 1.0 : 0.0,
            minY: 0,
            maxY: maxY,
            lineBarsData: [
              LineChartBarData(
                spots: chartSpots,
                isCurved: false,
                color: const Color(0xFF8D2929),
                barWidth: 2,
                dotData: const FlDotData(show: true),
                belowBarData: BarAreaData(show: false),
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                fitInsideVertically: true,
                getTooltipColor: (_) => Colors.white,
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    final index = spot.x.toInt();
                    final date = _formatDate(displayHistory[index]['date']);
                    final uptime = displayHistory[index]['uptime'];
                    return LineTooltipItem(
                      '$date\n$uptime',
                      const TextStyle(
                        color: Color(0xFF8D2929),
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String rawDate) {
    try {
      final parsed = DateTime.parse(rawDate);
      return DateFormat('dd/MM').format(parsed);
    } catch (_) {
      return rawDate;
    }
  }
}
