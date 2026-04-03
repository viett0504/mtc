import 'package:flutter/material.dart';

class StepCircle extends StatelessWidget {
  final int stepNumber;
  final String label;
  final int currentStep;

  const StepCircle({
    super.key,
    required this.stepNumber,
    required this.label,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = currentStep == stepNumber;
    final bool isCompleted = currentStep >= stepNumber;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive || isCompleted
                  ? const Color(0xFF8D2929)
                  : Colors.blueGrey,
              width: 1.5,
            ),
            color: Colors.white,
          ),
          child: Center(
            child: Text(
              stepNumber.toString().padLeft(2, '0'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isActive || isCompleted
                    ? const Color(0xFF8D2929)
                    : Colors.blueGrey,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 95,
          height: 40,
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isActive || isCompleted
                  ? const Color(0xFF8D2929)
                  : Colors.blueGrey,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
