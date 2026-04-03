import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';

class CalendarDetail extends StatelessWidget {
  final List<TimeKeepingDetail> listDetail;

  const CalendarDetail({this.listDetail = const [], super.key});

  Widget _buildHeader() => Builder(
        builder: (context) {
          if (listDetail.isEmpty) {
            return const SizedBox.shrink();
          }
          final colorData = listDetail.first.color;
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 16),
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | colorData.attendancePlan),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('Giờ kế hoạch', style: TextStyles.caption),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | colorData.attendanceError),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('Lỗi chấm công', style: TextStyles.caption),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | colorData.attendanceActual),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('Giờ thực tế', style: TextStyles.caption),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | colorData.bizTrip),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('Công tác', style: TextStyles.caption),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | colorData.off),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('Off', style: TextStyles.caption),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | colorData.ot),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('OT', style: TextStyles.caption),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | colorData.leave),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('Nghỉ phép', style: TextStyles.caption),
                  ],
                ),
              ],
            ),
          );
        },
      );

  Widget _buildCalendarItem(TimeKeepingDetail detail) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              detail.date.fullDayNameTimeFormat(),
              style: TextStyles.caption2,
            ),
          ),
          Container(
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 4),
            color: Color(0xFF000000 | detail.color.attendancePlan),
            child: Text(
              detail.validDateDisplay,
              style: TextStyles.caption2,
            ),
          ),
          ...List.generate(detail.attendances.length, (index) {
            final attendance = detail.attendances[index];
            return Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Color(0xFF000000 | detail.color.attendanceActual),
              child: Text(
                attendance.realDateDisplay,
                style: TextStyles.caption2,
              ),
            );
          }),
          ...List.generate(detail.leaves.length, (index) {
            final leave = detail.leaves[index];
            return Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Color(0xFF000000 | detail.color.leave),
              child: Column(
                children: [
                  Text(
                    leave.realDateDisplay,
                    style: TextStyles.caption2,
                  ),
                  Text(
                    leave.name.isEmpty ? 'Không có lý do' : leave.name,
                    style: TextStyles.caption,
                  ),
                ],
              ),
            );
          }),
          ...List.generate(detail.overtimePlans.length, (index) {
            final overTime = detail.overtimePlans[index];
            return Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Color(0xFF000000 | detail.color.ot),
              child: Column(
                children: [
                  Text(
                    overTime.realDateDisplay,
                    style: TextStyles.caption2,
                  ),
                  Text(
                    overTime.name.isEmpty ? 'Tăng ca' : overTime.name,
                    style: TextStyles.caption,
                  ),
                ],
              ),
            );
          }),
          ...List.generate(detail.missionPlans.length, (index) {
            final mission = detail.missionPlans[index];
            return Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Color(0xFF000000 | detail.color.bizTrip),
              child: Column(
                children: [
                  Text(
                    mission.realDateDisplay,
                    style: TextStyles.caption2,
                  ),
                  Text(
                    mission.name.isEmpty ? 'Công tác' : mission.name,
                    style: TextStyles.caption,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: listDetail.length,
          itemBuilder: (itemBuilder, index) {
            return _buildCalendarItem(listDetail[index]);
          },
        ),
      ],
    );
  }
}
