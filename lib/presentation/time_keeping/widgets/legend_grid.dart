import 'package:base_getx/presentation/time_keeping/widgets/legend_item.dart';
import 'package:flutter/material.dart';

class LegendGrid extends StatelessWidget {
  const LegendGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 16,
      runSpacing: 12,
      children: [
        LegendItem(color: Colors.green, text: 'Giờ kế hoạch'),
        LegendItem(color: Colors.white, text: 'Giờ thực tế'),
        LegendItem(color: Color(0xFFE0E0E0), text: 'Off'),
        LegendItem(color: Colors.pink, text: 'OT'),
        LegendItem(color: Colors.red, text: 'Lỗi chấm công'),
        LegendItem(color: Colors.blue, text: 'Công tác'),
        LegendItem(color: Color(0xFFE0C341), text: 'Nghỉ phép'),
      ],
    );
  }
}
