// widgets/request_header.dart

import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class RequestHeader extends StatelessWidget {
  final String? title;
  final String status;

  const RequestHeader({super.key, this.title, required this.status});

  Color _statusColor(String status) {
    switch (status) {
      case 'Chờ duyệt':
        return Colors.orange;
      case 'Đã duyệt':
        return Colors.green;
      case 'Từ chối':
        return Colors.redAccent;
      case 'Đã huỷ':
        return Colors.red;
      case 'Đã gửi':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title ?? '---',
            style: TextStyles.text14,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            style: TextStyles.text14,
          ),
        ),
      ],
    );
  }
}
