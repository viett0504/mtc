import 'package:flutter/material.dart';

class PriorityStarPicker extends StatelessWidget {
  final int value; // 0..4
  final ValueChanged<int> onChanged;

  const PriorityStarPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Độ ưu tiên', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: List.generate(3, (i) {
            final filled = (i + 1) <= value;
            return InkWell(
              onTap: () => onChanged(i + 1),
              child: Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Icon(
                  filled ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 32,
                  color: Colors.black,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}