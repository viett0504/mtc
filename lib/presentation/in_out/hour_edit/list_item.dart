import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';

class InOutItem extends StatelessWidget {
  static const String _plannedTime = 'Giờ kế hoạch';
  static const String _actualTime = 'Giờ thực tế';
  static const String _startPrefix = 'Bắt đầu: ';
  static const String _endPrefix = 'Kết thúc: ';
  static const String _editCheckIn = 'Sửa giờ vào';
  static const String _editCheckOut = 'Sửa giờ ra';

  final InOut inOut;
  final Function()? onTapCheckIn;
  final Function()? onTapCheckOut;

  const InOutItem({
    super.key,
    this.onTapCheckIn,
    this.onTapCheckOut,
    required this.inOut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Date Header
          Text(inOut.date.fullDayNameTimeFormat(), style: _headerStyle),
          _buildSectionDivider(),

          // Giờ kế hoạch
          _buildTimeSection(
            title: _plannedTime,
            startTime: inOut.validCheckIn.fullHour2(),
            endTime: inOut.validCheckOut.fullHour2(),
          ),
          _buildSectionDivider(),

          // Giờ thực tế
          _buildTimeSection(
            title: _actualTime,
            startTime: inOut.checkIn.fullHour2(),
            endTime: inOut.checkOut.fullHour2(),
          ),

          // Vạch chia cuối cùng
          const Padding(
            padding: EdgeInsets.only(
              top: 8,
              bottom: 8,
            ),
            child: Divider(color: AppColors.border, height: 1),
          ),

          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildActionButton(
                label: _editCheckIn,
                onPressed: onTapCheckIn,
              ),
              Container(
                height: 18,
                width: 1,
                color: AppColors.border,
              ),
              _buildActionButton(
                label: _editCheckOut,
                onPressed: onTapCheckOut,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Styles - Định nghĩa ở cấp độ class để tái sử dụng
  TextStyle get _headerStyle => TextStyles.bodyText.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      );

  TextStyle get _titleStyle => TextStyles.bodyText.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade700,
      );

  TextStyle get _timeStyle => TextStyles.caption.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: Colors.black87,
      );

  TextStyle get _buttonTextStyle => TextStyles.caption.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      );

  // Helper Widgets
  Widget _buildSectionDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Divider(color: AppColors.border, height: 1),
    );
  }

  Widget _buildTimeSection({
    required String title,
    required String startTime,
    required String endTime,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _titleStyle),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$_startPrefix$startTime', style: _timeStyle),
            Text('$_endPrefix$endTime', style: _timeStyle),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required Function()? onPressed,
  }) {
    return Expanded(
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size(50, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: AppColors.primary,
        ),
        onPressed: onPressed,
        child: Text(label, style: _buttonTextStyle),
      ),
    );
  }
}
