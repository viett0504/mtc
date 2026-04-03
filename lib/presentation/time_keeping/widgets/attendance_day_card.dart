import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping_v2/work_log.dart';
import 'package:base_getx/presentation/time_keeping/widgets/legend_grid.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_date_data.dart';

class AttendanceDayCard extends StatelessWidget {
  final DateTime date;
  final AttendanceDateModel dateModel;

  const AttendanceDayCard({
    super.key,
    required this.date,
    required this.dateModel,
  });

  @override
  Widget build(BuildContext context) {
    // Kiểm tra có work hoặc OT không (bao gồm cả "Không phân ca")
    final hasAnyData = dateModel.work.isNotEmpty || dateModel.ot.isNotEmpty;

    // Nếu không có data gì cả thì return empty
    if (!hasAnyData) return const SizedBox();

    final weekdayText = DateFormat('EEEE dd/MM/yyyy', 'vi_VN').format(date);

    return Column(
      children: [
        const SizedBox(height: 12),
        const LegendGrid(),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade100, Colors.blue.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 18, color: Colors.blue.shade700),
                    const SizedBox(width: 10),
                    Text(
                      weekdayText,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Hiển thị work shifts (bao gồm cả "Không phân ca")
              if (dateModel.work.isNotEmpty) ..._buildWorkShifts(),

              // Hiển thị OT shifts nếu có
              if (dateModel.ot.isNotEmpty) ...[
                if (dateModel.work.isNotEmpty) const SizedBox(height: 20),
                ..._buildOTShifts(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildWorkShifts() {
    return [
      _buildSectionHeader(
        title: 'Ca làm việc',
        icon: Icons.work_outline,
        color: Colors.blue.shade600,
      ),
      const SizedBox(height: 12),
      ...dateModel.work.asMap().entries.map((entry) {
        final index = entry.key;
        final shift = entry.value;
        return Padding(
          padding: EdgeInsets.only(bottom: index < dateModel.work.length - 1 ? 6 : 0),
          child: _buildShiftCard(shift, isOT: false),
        );
      }),
    ];
  }

  /// Build các ca OT
  List<Widget> _buildOTShifts() {
    return [
      _buildSectionHeader(
        title: 'Ca tăng ca (OT)',
        icon: Icons.access_time,
        color: Colors.orange,
      ),
      const SizedBox(height: 12),
      ...dateModel.ot.asMap().entries.map((entry) {
        final index = entry.key;
        final shift = entry.value;
        return Padding(
          padding: EdgeInsets.only(bottom: index < dateModel.ot.length - 1 ? 6 : 0),
          child: _buildShiftCard(shift, isOT: true),
        );
      }),
    ];
  }

  /// Header cho mỗi section
  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  /// Card cho mỗi ca (work hoặc OT)
  Widget _buildShiftCard(dynamic shift, {required bool isOT}) {
    final shiftCode = shift.shiftCode ?? '--';
    final validCheckIn = shift.validCheckIn;
    final validCheckOut = shift.validCheckOut;
    final logs = shift.logs ?? [];
    final workDutyHour = shift.workDutyHour ?? 0;
    final totalValidWorkedHours = shift.totalValidWorkedHours ?? 0;
    final isEnough = shift.isEnough ?? false;
    // print("validCheckInvalid==================CheckIn$validCheckIn");
    // print("logslogslogslogs==================CheckIn$logs");
    // print("logslogslogslogs==================CheckIn$logs");

    // Kiểm tra nếu là ngày không phân ca
    final isNoShift = shiftCode == 'Không phân ca';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Thông tin ca
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color:
                            isNoShift ? Colors.grey.shade200 : (isOT ? Colors.orange.shade100 : Colors.blue.shade100),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        shiftCode,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color:
                              isNoShift ? Colors.grey.shade700 : (isOT ? Colors.orange.shade800 : Colors.blue.shade800),
                        ),
                      ),
                    ),
                    if (!isNoShift) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${workDutyHour.toStringAsFixed(1)} giờ',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!isNoShift) _buildStatusBadge(isEnough, totalValidWorkedHours, workDutyHour),
            ],
          ),
          if (!isNoShift) ...[
            const SizedBox(height: 14),
            Container(
              height: 1,
              color: Colors.grey.shade200,
            ),
            const SizedBox(height: 14),

            /// Giờ kế hoạch
            _buildInfoRow(
              icon: Icons.schedule,
              label: 'Giờ kế hoạch',
              value:
                  '${DateFormatterUtil().formatHourSecond(validCheckIn ?? '--')} - ${DateFormatterUtil().formatHourSecond(validCheckOut ?? '--')}',
              color: Colors.green,
            ),

            const SizedBox(height: 12),

            /// Logs chấm công
            if (logs.isNotEmpty) ...[
              _buildInfoRow(
                icon: Icons.touch_app,
                label: 'Chấm công',
                value: '',
                color: Colors.grey.shade700,
              ),
              const SizedBox(height: 8),
              ...logs.map((log) => _buildLogItem(log)),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, size: 20, color: Colors.red.shade700),
                    const SizedBox(width: 8),
                    Text(
                      'Chưa chấm công',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            /// Tổng giờ làm
            if (logs.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isEnough ? Colors.green.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      isEnough ? Icons.check_circle : Icons.warning_amber_rounded,
                      size: 20,
                      color: isEnough ? Colors.green.shade700 : Colors.orange.shade700,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${totalValidWorkedHours.toStringAsFixed(2)} giờ / ${workDutyHour.toStringAsFixed(1)} giờ',
                      style: TextStyle(
                        fontSize: 14,
                        color: isEnough ? Colors.green.shade700 : Colors.orange.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            // Hiển thị thông báo "Không phân ca" rõ ràng hơn
            const SizedBox(height: 10),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_busy,
                      size: 20,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Không có ca làm việc',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }

  /// Status badge (hợp lệ / không hợp lệ)
  Widget _buildStatusBadge(bool isEnough, double worked, double required) {
    // Xác định trạng thái
    String statusText;
    IconData statusIcon;

    if (isEnough) {
      statusText = 'Hợp lệ';
      statusIcon = Icons.check_circle;
    } else {
      if (worked >= required) {
        statusText = 'Vi phạm';
        statusIcon = Icons.warning;
      } else {
        statusText = 'Thiếu giờ';
        statusIcon = Icons.close;
      }
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: isEnough ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon,
            size: 13,
            color: Colors.white,
          ),
          const SizedBox(width: 3),
          Text(
            statusText,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Info row
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        if (value.isNotEmpty)
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  /// Log item
  Widget _buildLogItem(dynamic log) {
    final checkIn = log.checkIn ?? '';
    final checkOut = log.checkOut ?? '';
    final isIncomplete = checkOut.trim().isEmpty;
    final backgroundColor = _safeColorFromHex(log.color);
    final textColor = _getContrastTextColor(backgroundColor);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time, size: 16, color: textColor.withOpacity(0.8)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isIncomplete
                    ? '${DateFormatterUtil().formatHourSecond(checkIn)} - (chưa checkout)'
                    : '${DateFormatterUtil().formatHourSecond(checkIn)} - ${DateFormatterUtil().formatHourSecond(checkOut)}',
                style: TextStyle(
                  fontSize: 14,
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (isIncomplete)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Chưa checkout',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Tính độ sáng của màu và trả về màu text phù hợp (đen hoặc trắng)
  Color _getContrastTextColor(Color backgroundColor) {
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }

  Color _safeColorFromHex(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) {
      return Colors.grey.shade100;
    }

    if (hexColor.startsWith('#')) {
      hexColor = hexColor.substring(1);
    }

    if (hexColor.length != 6) {
      return Colors.grey.shade100;
    }

    try {
      return Color(int.parse('0xFF$hexColor'));
    } catch (e) {
      return Colors.grey.shade100;
    }
  }
}
