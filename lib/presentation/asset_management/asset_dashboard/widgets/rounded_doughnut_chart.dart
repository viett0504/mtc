import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/ring_painter.dart';
import 'package:flutter/material.dart';

class RoundedDoughnutChart extends StatelessWidget {
  const RoundedDoughnutChart({
    super.key,
    required this.values,
    required this.colors,
    required this.size,
    required this.thickness,
    this.startAngleDeg = -90,
    this.gapDeg = 0,
    this.centerText,
    this.trackColor = const Color(0xFFF4F7FF),
    this.labels,
    this.labelStyle,
    this.labelRadiusOffset = 0, // Thêm tham số này
  });

  final List<double>? values;
  final List<Color> colors;
  final double size;
  final double thickness;
  final double startAngleDeg;
  final double gapDeg;
  final Widget? centerText;
  final Color trackColor;
  final List<num>? labels;
  final TextStyle? labelStyle;
  final double labelRadiusOffset; // Điều chỉnh khoảng cách text

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: RingPainter(
              sweeps: const [360],
              paints: [
                Paint()
                  ..style = PaintingStyle.stroke
                  ..color = trackColor
                  ..strokeWidth = thickness
                  ..strokeCap = StrokeCap.round,
              ],
              startAngleDeg: startAngleDeg,
              gapDeg: 0,
            ),
          ),
          CustomPaint(
            size: Size.square(size),
            painter: RingPainter(
              sweeps: _toSweeps(values!),
              paints: colors
                  .map(
                    (c) => Paint()
                      ..style = PaintingStyle.stroke
                      ..color = c
                      ..strokeWidth = thickness
                      ..strokeCap = StrokeCap.round,
                  )
                  .toList(),
              startAngleDeg: startAngleDeg,
              gapDeg: gapDeg,
              labels: labels,
              labelStyle: labelStyle,
              labelRadiusOffset: labelRadiusOffset, // Truyền vào
            ),
          ),
          if (centerText != null) centerText!,
        ],
      ),
    );
  }

  static List<double> _toSweeps(List<double> values) {
    final total = values.fold<double>(0, (p, e) => p + (e.isFinite ? e : 0));
    if (total <= 0) return List.filled(values.length, 0);
    return values.map((v) => (v / total) * 360.0).toList();
  }
}
