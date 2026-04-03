import 'package:base_getx/core/models/time_keeping/time_keeping_v2/work_log.dart';

class WorkShift {
  final String shiftCode;
  final List<WorkLog> logs;
  final List<dynamic> otLogs;
  final bool isEnough;
  final double workDutyHour;
  final double totalValidWorkedHours;
  final bool isWorkingDay;
  final bool isPublicHoliday;
  final String? validCheckIn;
  final String? validCheckOut;
  final String color;

  WorkShift({
    required this.shiftCode,
    required this.logs,
    required this.otLogs,
    required this.isEnough,
    required this.workDutyHour,
    required this.totalValidWorkedHours,
    required this.isWorkingDay,
    required this.isPublicHoliday,
    required this.validCheckIn,
    required this.validCheckOut,
    required this.color,
  });

  factory WorkShift.fromJson(Map<String, dynamic> json) {
    return WorkShift(
      shiftCode: json['shift_code'] ?? '',
      logs: (json['logs'] as List<dynamic>)
          .map((e) => WorkLog.fromJson(e))
          .toList(),
      otLogs: json['ot_logs'] ?? [],
      isEnough: json['is_enough'] ?? false,
      workDutyHour: (json['work_duty_hour'] ?? 0).toDouble(),
      totalValidWorkedHours: (json['total_valid_worked_hours'] ?? 0).toDouble(),
      isWorkingDay: json['is_working_day'] ?? false,
      isPublicHoliday: json['is_public_holiday'] ?? false,
      validCheckIn: json['valid_check_in'],
      validCheckOut: json['valid_check_out'],
      color: json['color'] ?? '',
    );
  }
}
