// Leave Request Item Widget
import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/extensions/widget_extension.dart';
import 'package:flutter/material.dart';

class LeaveRequestItem extends StatelessWidget {
  final dynamic leave;
  final bool isMyRequest;
  final VoidCallback onTap;

  const LeaveRequestItem({
    super.key,
    required this.leave,
    required this.isMyRequest,
    required this.onTap,
  });

  static const String _kLeaveHoursPrefix = 'Giờ nghỉ: ';
  static const String _kLeaveHoursSuffix = ' giờ';

  @override
  Widget build(BuildContext context) {
    final state = leave.stateList;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFFD2D2D2),
              blurRadius: 0.5,
              offset: Offset(2.0, 2.0),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(
              Assets.images.leaveBadge.path,
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 8),
            Expanded(child: _buildLeaveInfo()),
            _buildLeaveStatus(state),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          leave.holidayStatusId.name,
          style: TextStyles.caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (!isMyRequest)
          Text(
            leave.employeeId.name ?? '',
            style: TextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        Text(
          DateTime.parse(leave.dateFrom).fullDateTimeComma(),
          style: TextStyles.caption.copyWith(
            fontSize: 12,
            color: const Color(0xFF737373),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaveStatus(LeaveState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: getStatusColor(state),
          ),
          child: Text(
            state.title,
            style: TextStyles.caption.copyWith(
              color: getStatusTextColor(state),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$_kLeaveHoursPrefix${double.parse((leave.numberOfDays * 8).toStringAsFixed(2))}$_kLeaveHoursSuffix',
          style: TextStyles.caption.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
