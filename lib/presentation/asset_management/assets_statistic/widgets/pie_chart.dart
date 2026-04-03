import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';


class PieData {
  final double value;
  final Color color;
  final String title;

  PieData({required this.value, required this.color, required this.title});
}

class BuildPieChart extends StatefulWidget  {
  final List<PieData> data;
  const BuildPieChart({super.key, required this.data});

  @override
  State<BuildPieChart> createState() => _BuildPieChartState();
}

class _BuildPieChartState extends State<BuildPieChart> {

  int _isTouchIndex = 0;
  @override
  Widget build(BuildContext context) {
    final total = widget.data.fold(0.0, (sum, item) => sum + item.value);
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 0,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, PieTouchResponse? pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions || pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
                      _isTouchIndex = -1;
                    } else {
                      _isTouchIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                    }
                  });
                },
              ),
              sections: widget.data.asMap().map((index, item) {
                // final isSelected = index == _isTouchIndex;
                return MapEntry(
                  index,
                  PieChartSectionData(
                    value: item.value,
                    color: item.color,
                    title: '${((item.value / total) * 100).toStringAsFixed(0)}%',
                    radius: 100,
                    titleStyle: TextStyles.heading2.copyWith(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }).values.toList(),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Column(
          children: widget.data.asMap().entries.map((entry) {
            final item = entry.value;
            return buildLegend(item, total);
          }).toList(),
        ),
      ],
    );
  }
}

Widget buildLegend(PieData data, double total) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: data.color,
              ),
            ),
            Text(
              data.title,
              style: TextStyles.caption2
            ),
          ],
        ),
        Text(
          data.value.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},'),
          style: TextStyles.bodyText,
        ),
      ],
    ),
  );
}

