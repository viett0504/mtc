import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class ItemTop extends StatelessWidget {
  final String name;
  final int total;
  final int expired;
  final int index; // Xóa giá trị mặc định

  const ItemTop({
    super.key,
    required this.name,
    required this.expired,
    required this.total,
    required this.index, // Yêu cầu index bắt buộc
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF8D2929).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: TextStyles.caption2.copyWith(
                color: const Color(0xFF8D2929),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyles.caption2,
                ),
                Text(
                  '$total công việc',
                  style: const TextStyle(
                    fontFamily: 'Lexend',
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(12),),
            child: Text(
              '$expired quá hạn',
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontWeight: FontWeight.w400,
                fontSize: 12,
                color: Colors.white
              ),
            ),
          ),
        ],
      ),
    );
  }
}