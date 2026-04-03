import 'package:flutter/material.dart';

class WaveformVisualizer extends StatelessWidget {
  final List<double> amplitudes;
  final double height;

  const WaveformVisualizer({super.key, required this.amplitudes, this.height = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _WavePainter(amplitudes),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final List<double> amplitudes;

  _WavePainter(this.amplitudes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final double spacing = size.width / amplitudes.length;
    final double centerY = size.height / 2;

    for (int i = 0; i < amplitudes.length; i++) {
      double x = i * spacing;
      double y = amplitudes[i] * size.height / 2;
      canvas.drawLine(Offset(x, centerY - y), Offset(x, centerY + y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
