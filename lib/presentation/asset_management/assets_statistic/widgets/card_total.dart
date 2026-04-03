import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

class CardTotal extends StatelessWidget {
  final String title;
  final int totalAmount;
  final String describe;

  const CardTotal({
    super.key, required this.title, required this.totalAmount, required this.describe,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = NumberFormat('#,###', 'en_US').format(totalAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyles.title.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 5,), // Added const
        Text(
          formatted,
          style: TextStyles.title.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 5,), // Added const
        Text(
          describe,
          style: TextStyles.title.copyWith(color: const Color(0xFF737373)), // Added const
        ),

      ],
    );
  }
}