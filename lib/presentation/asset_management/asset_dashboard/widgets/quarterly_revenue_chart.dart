// lib/widgets/quarterly_revenue_chart.dart

import 'package:base_getx/core/models/asset_dashboard/asset_activity_chart_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class QuarterlyRevenueChart extends StatefulWidget {
  final AssetActivityChartData chartData;

  const QuarterlyRevenueChart({
    super.key,
    required this.chartData,
  });

  @override
  State<QuarterlyRevenueChart> createState() => _QuarterlyRevenueChartState();
}

class _QuarterlyRevenueChartState extends State<QuarterlyRevenueChart> {
  int? _touchedIndex;
  Offset? _touchedPosition;

  @override
  Widget build(BuildContext context) {
    final allItems = widget.chartData.items;

    if (allItems.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: Text('Không có dữ liệu trong khoảng thời gian này'),
          ),
        ),
      );
    }

    final maxY = _calculateMaxY(allItems);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 350,
            child: Padding(
              padding: const EdgeInsets.only(right: 16, top: 16, bottom: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Bar Chart Layer
                      BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: maxY,
                          minY: 0,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipColor: (group) => Colors.blueGrey,
                              tooltipRoundedRadius: 8,
                              tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                final month = allItems[group.x.toInt()].month;
                                final labels = ['Cấp phát', 'Điều chuyển'];
                                final values = [
                                  allItems[group.x.toInt()].allocation,
                                  allItems[group.x.toInt()].transfer,
                                ];

                                return BarTooltipItem(
                                  '${_formatMonth(month)}\n${labels[rodIndex]}: ${values[rodIndex]}',
                                  const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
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
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() >= 0 && value.toInt() < allItems.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        _formatMonth(allItems[value.toInt()].month),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                                reservedSize: 40,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 42,
                                interval: _calculateInterval(maxY),
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: _calculateInterval(maxY),
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey.shade300,
                                strokeWidth: 1,
                              );
                            },
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border(
                              left: BorderSide(color: Colors.grey.shade300),
                              bottom: BorderSide(color: Colors.grey.shade300),
                            ),
                          ),
                          barGroups: _getBarGroups(allItems),
                        ),
                      ),
                      // Line Chart Overlay với GestureDetector
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 42, bottom: 40),
                          child: GestureDetector(
                            onTapDown: (details) {
                              _handleTap(details.localPosition, constraints.biggest);
                            },
                            onTapUp: (_) {
                              setState(() {
                                _touchedIndex = null;
                                _touchedPosition = null;
                              });
                            },
                            onTapCancel: () {
                              setState(() {
                                _touchedIndex = null;
                                _touchedPosition = null;
                              });
                            },
                            child: CustomPaint(
                              painter: LineChartPainter(
                                items: allItems,
                                maxY: maxY,
                                touchedIndex: _touchedIndex,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Tooltip overlay
                      if (_touchedIndex != null && _touchedPosition != null)
                        Positioned(
                          left: _touchedPosition!.dx,
                          top: _touchedPosition!.dy,
                          child: _buildTooltip(allItems[_touchedIndex!]),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildLegend(),
        ],
      ),
    );
  }

  void _handleTap(Offset position, Size size) {
    final adjustedSize = Size(size.width - 42, size.height - 40);

    // Tìm điểm gần nhất
    int? nearestIndex;
    double minDistance = double.infinity;

    for (int i = 0; i < widget.chartData.items.length; i++) {
      final xRatio = (i + 0.5) / widget.chartData.items.length;
      final x = adjustedSize.width * xRatio;

      final yValue = widget.chartData.items[i].equipment.toDouble();
      final yRatio = yValue / _calculateMaxY(widget.chartData.items);
      final y = adjustedSize.height - (adjustedSize.height * yRatio);

      final distance = (Offset(x, y) - position).distance;

      // Chỉ chọn nếu cách < 30 pixels
      if (distance < 30 && distance < minDistance) {
        minDistance = distance;
        nearestIndex = i;
      }
    }

    if (nearestIndex != null) {
      setState(() {
        _touchedIndex = nearestIndex;

        // Tính vị trí tooltip
        final xRatio = (nearestIndex! + 0.5) / widget.chartData.items.length;
        final x = adjustedSize.width * xRatio + 42; // +42 vì padding left

        final yValue = widget.chartData.items[nearestIndex].equipment.toDouble();
        final yRatio = yValue / _calculateMaxY(widget.chartData.items);
        final y = adjustedSize.height - (adjustedSize.height * yRatio) + 16; // +16 vì padding top

        _touchedPosition = Offset(x, y - 60); // -60 để tooltip hiện phía trên điểm
      });
    }
  }

  Widget _buildTooltip(AssetActivityChartItem item) {
    return Transform.translate(
      offset: const Offset(-50, 0), // Center tooltip
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFB37070),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${_formatMonth(item.month)}\nĐề xuất: ${item.equipment}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBarGroups(List<AssetActivityChartItem> items) {
    const allocationColor = Color(0xFFA3DE8B);
    const transferColor = Color(0xFFF5B001);

    return List.generate(items.length, (index) {
      return BarChartGroupData(
        x: index,
        barsSpace: 4,
        barRods: [
          BarChartRodData(
            toY: items[index].allocation.toDouble(),
            color: allocationColor,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
          BarChartRodData(
            toY: items[index].transfer.toDouble(),
            color: transferColor,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
        ],
      );
    });
  }

  String _formatMonth(String month) {
    try {
      final date = DateFormat('yyyy-MM').parse(month);
      return DateFormat('MM/yyyy').format(date);
    } catch (e) {
      return month;
    }
  }

  double _calculateMaxY(List<AssetActivityChartItem> items) {
    double max = 0;

    for (var item in items) {
      final values = [
        item.equipment.toDouble(),
        item.allocation.toDouble(),
        item.transfer.toDouble(),
      ];
      final itemMax = values.reduce((a, b) => a > b ? a : b);
      if (itemMax > max) max = itemMax;
    }

    if (max == 0) max = 10;

    final interval = _calculateInterval(max);
    return ((max / interval).ceil() * interval).toDouble();
  }

  double _calculateInterval(double maxValue) {
    if (maxValue <= 50) return 10.0;
    if (maxValue <= 100) return 10.0;
    if (maxValue <= 500) return 50.0;
    if (maxValue <= 1000) return 100.0;
    return 200.0;
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _legendItem('Đề xuất', const Color(0xFFB37070), isBar: false),
        _legendItem('Cấp phát', const Color(0xFFA3DE8B), isBar: true),
        _legendItem('Điều chuyển', const Color(0xFFF5B001), isBar: true),
      ],
    );
  }

  Widget _legendItem(String label, Color color, {required bool isBar}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isBar ? 16 : 24,
          height: isBar ? 16 : 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: isBar ? BorderRadius.circular(2) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

// Custom Painter để vẽ Line Chart
class LineChartPainter extends CustomPainter {
  final List<AssetActivityChartItem> items;
  final double maxY;
  final int? touchedIndex;

  LineChartPainter({
    required this.items,
    required this.maxY,
    this.touchedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFFB37070)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dotPaint = Paint()
      ..color = const Color(0xFFB37070)
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final touchedDotPaint = Paint()
      ..color = const Color(0xFFB37070)
      ..style = PaintingStyle.fill;

    final path = Path();
    final points = <Offset>[];

    // Tính toán vị trí các điểm
    for (int i = 0; i < items.length; i++) {
      final xRatio = (i + 0.5) / items.length;
      final x = size.width * xRatio;

      final yValue = items[i].equipment.toDouble();
      final yRatio = yValue / maxY;
      final y = size.height - (size.height * yRatio);

      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Vẽ đường line
    canvas.drawPath(path, paint);

    // Vẽ các điểm
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final isTouched = touchedIndex == i;

      if (isTouched) {
        // Điểm được chạm - vẽ lớn hơn
        canvas.drawCircle(point, 7, touchedDotPaint);
        canvas.drawCircle(point, 7, dotBorderPaint);
      } else {
        // Điểm bình thường
        canvas.drawCircle(point, 5, dotPaint);
        canvas.drawCircle(point, 5, dotBorderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant LineChartPainter oldDelegate) {
    return oldDelegate.items != items || oldDelegate.maxY != maxY || oldDelegate.touchedIndex != touchedIndex;
  }
}
