// _validation_hint.dart
import 'package:flutter/material.dart';

/// Widget hiển thị gợi ý hoặc thông báo lỗi validation nhỏ.
class ValidationHint extends StatelessWidget {
  final String text;
  final IconData icon;

  const ValidationHint({
    super.key,
    required this.text,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.orange.shade700),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(fontSize: 12, color: Colors.orange.shade700),
          ),
        ],
      ),
    );
  }
}
