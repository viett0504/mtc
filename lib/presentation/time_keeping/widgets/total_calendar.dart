import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class TotalCalendar extends StatelessWidget {
  final Map<String, dynamic> totalCalendar;

  const TotalCalendar({required this.totalCalendar, super.key});

  Widget _buildSection(String title, List items) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.border,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                ...items.map(
                  (e) {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              e['label'],
                              style: TextStyles.caption.copyWith(
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Text(
                              e['total'] != null
                                  ? '${e['count']}/${e['total']}'
                                  : '${e['count']}',
                              style: TextStyles.caption.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          color: AppColors.border,
                          height: 1,
                          margin: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ],
                    );
                  },
                ),
                Text(
                  'Xem chi tiết',
                  style: TextStyles.caption.copyWith(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF9A0034),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 16),
          height: 1,
          color: AppColors.divider,
        ),
        _buildSection('Ngày làm việc', [
          {
            'label': 'Số ngày làm việc',
            'count': totalCalendar['workingDays'] ?? "",
            'total': totalCalendar['totalWorkingDays'] ?? "",
          },
          {
            'label': 'Số giờ làm việc',
            'count': totalCalendar['workingHours'] ?? "",
            'total': totalCalendar['totalWorkingHours'] ?? "",
          },
        ]),
        _buildSection('Ngày nghỉ', [
          {
            'label': 'Số ngày nghỉ',
            'count': totalCalendar['leaveDays'] ?? "",
            'total': totalCalendar['totalLeaveDays'] ?? "",
          },
          {
            'label': 'Số giờ nghỉ',
            'count': totalCalendar['leaveHours'] ?? "",
            'total': totalCalendar['totalLeaveHours'] ?? "",
          },
        ]),
        _buildSection('Đi sớm về muộn', [
          {
            'label': 'Số ngày đi muộn',
            'count': totalCalendar['lateComingDays'] ?? "",
          },
          {
            'label': 'Số ngày về sớm',
            'count': totalCalendar['earlyLeavingDays'] ?? "",
          },
        ]),
        _buildSection('Công tác', [
          {
            'label': 'Ngày công tác',
            'count': totalCalendar['businessDays'] ?? "",
            'total': totalCalendar['totalBusinessDays'] ?? "",
          },
        ]),
        _buildSection('OT - Tăng ca', [
          {
            'label': 'Số ngày OT',
            'count': totalCalendar['otDays'] ?? "",
          },
          {
            'label': 'Giờ ngày tăng ca',
            'count': totalCalendar['otHours'] ?? "",
          },
        ]),
      ],
    );
  }
}
