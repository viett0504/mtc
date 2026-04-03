import 'package:flutter/material.dart';
import 'dart:math' as math;

class RingPainter extends CustomPainter {
  RingPainter({
    required this.sweeps,
    required this.paints,
    required this.startAngleDeg,
    required this.gapDeg,
    this.labels,
    this.labelStyle,
    this.labelRadiusOffset = 0, // Offset để điều chỉnh khoảng cách text
  });

  final List<double> sweeps;
  final List<Paint> paints;
  final double startAngleDeg;
  final double gapDeg;
  final List<num>? labels;
  final TextStyle? labelStyle;
  final double labelRadiusOffset; // Dương = ra ngoài, âm = vào trong

  @override
  void paint(Canvas canvas, Size size) {
    if (paints.isEmpty) return;

    final sw = paints.first.strokeWidth;
    final rect = Rect.fromLTWH(
      sw / 2,
      sw / 2,
      size.width - sw,
      size.height - sw,
    );

    double current = startAngleDeg * math.pi / 180.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (rect.width / 2) + (sw / 2) + labelRadiusOffset; // Thêm offset

    for (int i = 0; i < sweeps.length && i < paints.length; i++) {
      final rawSweepDeg = sweeps[i];
      if (rawSweepDeg <= 0) continue;

      final sweepDeg = (rawSweepDeg - (i < sweeps.length - 1 ? gapDeg : 0)).clamp(0, 360).toDouble();
      final sweepRad = sweepDeg * math.pi / 180.0;

      // Vẽ cung
      canvas.drawArc(rect, current, sweepRad, false, paints[i]);

      // Vẽ text nếu có
      if (labels != null && i < labels!.length && sweepDeg > 10) {
        final middleAngle = current + sweepRad / 2; // Góc giữa cung

        // Tính vị trí text ở giữa cung
        final textX = center.dx + radius * math.cos(middleAngle);
        final textY = center.dy + radius * math.sin(middleAngle);

        final textSpan = TextSpan(
          text: labels![i].toString(),
          style: labelStyle ??
              const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
        );

        final textPainter = TextPainter(
          text: textSpan,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        );

        textPainter.layout();

        // Lưu trạng thái canvas
        canvas.save();

        // Di chuyển canvas đến vị trí text
        canvas.translate(textX, textY);

        // Xoay canvas theo góc của cung
        double rotationAngle = middleAngle + math.pi / 2;

        // Nếu text bị ngược, xoay thêm 180 độ
        if (rotationAngle > math.pi / 2 && rotationAngle < 3 * math.pi / 2) {
          rotationAngle += math.pi;
        }

        canvas.rotate(rotationAngle);

        // Vẽ text căn giữa hoàn toàn
        textPainter.paint(
          canvas,
          Offset(-textPainter.width / 2, -textPainter.height / 2),
        );

        // Khôi phục trạng thái canvas
        canvas.restore();
      }

      final stepDeg = sweepDeg + (i < sweeps.length - 1 ? gapDeg : 0);
      current += stepDeg * math.pi / 180.0;
    }
  }

  @override
  bool shouldRepaint(covariant RingPainter old) =>
      old.sweeps != sweeps ||
      old.paints != paints ||
      old.startAngleDeg != startAngleDeg ||
      old.gapDeg != gapDeg ||
      old.labels != labels ||
      old.labelStyle != labelStyle ||
      old.labelRadiusOffset != labelRadiusOffset;
}
