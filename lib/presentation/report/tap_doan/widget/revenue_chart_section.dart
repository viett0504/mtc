import 'package:base_getx/presentation/report/tap_doan/group_overview_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RevenueChartSection extends StatelessWidget {
  const RevenueChartSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GroupOverviewController>();

    return Column(
      children: [
        SizedBox(
          height: 300,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Obx(
                () => PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          controller.touchedIndex.value = -1;
                          return;
                        }
                        controller.touchedIndex.value = pieTouchResponse
                            .touchedSection!.touchedSectionIndex;
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 0,
                    centerSpaceRadius: 0,
                    sections: _buildChartSections(controller, context),
                  ),
                ),
              ),
              Obx(() {
                final index = controller.touchedIndex.value;
                if (index == -1) {
                  return const SizedBox.shrink();
                }
                final data = controller.chartData[index];
                return Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                        color: const Color(0xFF0D2C54),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]),
                    child: Column(
                      children: [
                        Text(
                          data.value.toInt().toString().replaceAllMapped(
                              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                              (Match m) => '${m[1]},'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '(${data.percentage}%)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildLegend(controller),
      ],
    );
  }

  List<PieChartSectionData> _buildChartSections(
      GroupOverviewController controller, BuildContext context) {
    return List.generate(controller.chartData.length, (i) {
      final bool isTouched = (i == controller.touchedIndex.value);
      final double radius = isTouched ? 120.0 : 130.0;
      final data = controller.chartData[i];

      return PieChartSectionData(
        color: data.color,
        value: data.percentage,
        radius: radius,
        showTitle: false,
        borderSide: isTouched
            ? BorderSide(
                color: Theme.of(context).scaffoldBackgroundColor, width: 4)
            : BorderSide.none,
      );
    });
  }

  Widget _buildLegend(GroupOverviewController controller) {
    return Wrap(
      spacing: 24.0,
      runSpacing: 12.0,
      alignment: WrapAlignment.center,
      children: controller.chartData.asMap().entries.map((entry) {
        final index = entry.key;
        final data = entry.value;
        return GestureDetector(
          onTap: () {
            if (controller.touchedIndex.value == index) {
              controller.touchedIndex.value = -1;
            } else {
              controller.touchedIndex.value = index;
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                color: data.color,
              ),
              const SizedBox(width: 8),
              Text(
                data.title,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
