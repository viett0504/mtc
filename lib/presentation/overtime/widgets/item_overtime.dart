import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ItemOvertime extends StatelessWidget {
  final OverTime overTime;
  final bool isMyRequest;
  final Function()? onTap;

  const ItemOvertime({
    super.key,
    this.onTap,
    required this.isMyRequest,
    required this.overTime,
  });

  Widget _buildStatus() {
    Color background = switch (overTime.otStatus) {
      OTStatus.confirm => const Color(0xFFFFE599),
      // OTStatus.draft => const Color(0xFFB8C8FF),
      OTStatus.done => const Color(0xFFB0E799),
      OTStatus.validate => const Color(0xFFB0E799),
      OTStatus.refuse => const Color(0xFFFEECEB),
      OTStatus.cancel => const Color(0xFFFEECEB),
      _ => AppColors.background
    };
    Color textColor = switch (overTime.otStatus) {
      OTStatus.confirm => const Color(0xFFDEA500),
      // OTStatus.draft => const Color(0xFF2D5EFF),
      OTStatus.done => const Color(0xFF38761D),
      OTStatus.validate => const Color(0xFF38761D),
      OTStatus.refuse => const Color(0xFFF04438),
      OTStatus.cancel => const Color(0xFFF04438),
      _ => AppColors.background
    };
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        overTime.otStatus.title,
        style: TextStyles.title.copyWith(color: textColor, fontSize: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final newDateData = DateTime.parse(overTime.date.toString());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
      child: ListTile(
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        dense: true,
        leading: SvgPicture.asset(
          Assets.images.icons.icOt.path,
          width: 32,
          height: 32,
        ),
        title: Text(
          overTime.title,
          style: TextStyles.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isMyRequest
                ? Container()
                : Text(
                    overTime.employeeId.name ?? '',
                    style: TextStyles.caption2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            Text(
              newDateData.dayMonthYear(),
              style: TextStyles.title.copyWith(
                color: AppColors.grayText,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: _buildStatus(),
        onTap: onTap,
      ),
    );
  }
}
