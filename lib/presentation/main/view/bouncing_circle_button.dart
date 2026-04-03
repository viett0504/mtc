import 'package:flutter/material.dart';

class BouncingCircleButton extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const BouncingCircleButton({
    super.key,
    required this.onTap,
    required this.child,
  });

  @override
  State<BouncingCircleButton> createState() => _BouncingCircleButtonState();
}

class _BouncingCircleButtonState extends State<BouncingCircleButton> {
  double _scale = 1.0;

  void _onTapDown(_) => setState(() => _scale = 0.9);
  void _onTapUp(_) => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 100),
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: const Color(0xFFF3D2D2), width: 4),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
