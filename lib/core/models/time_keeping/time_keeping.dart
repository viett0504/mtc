import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:json_annotation/json_annotation.dart';
part 'time_keeping.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TimeKeeping {
  final int id;
  final String name;
  final String eventType;
  final String startTime;
  final String endTime;
  final String description;
  final String state;
  final String? validCheckIn;
  final String? validCheckOut;
  final double lateAttendanceHours;
  final double earlyLeaveHours;
  final IdName resourceCalendarId;
  final int colorInt;

  TimeKeeping({
    this.id = 0,
    this.name = '',
    this.eventType = '',
    this.startTime = '',
    this.endTime = '',
    this.description = '',
    this.state = '',
    this.validCheckIn = '',
    this.validCheckOut = '',
    this.lateAttendanceHours = 0,
    this.earlyLeaveHours = 0,
    this.resourceCalendarId = const IdName.none(),
    this.colorInt = -1,
  });

  factory TimeKeeping.fromJson(Map<String, dynamic> json) => _$TimeKeepingFromJson(json);
  Map<String, dynamic> toJson() => _$TimeKeepingToJson(this);

  DateTime? get date {
    if (startTime.isNotEmpty) {
      return startTime.toDateTime();
    }
    return null;
  }

  TypeTimeKeeping get type {
    return switch (eventType) {
      "leave" => TypeTimeKeeping.leave,
      "ot" => TypeTimeKeeping.ot,
      "mission" => TypeTimeKeeping.mission,
      "attendance" => TypeTimeKeeping.attendance,
      "notAttendance" => TypeTimeKeeping.notAttendance,
      "error_attendance" => TypeTimeKeeping.error,
      _ => TypeTimeKeeping.off
    };
  }

  String get validDateDisplay => "${validCheckIn?.fullHour()} - ${validCheckOut?.fullHour()}";

  String get realDateDisplay => "${startTime.fullHour()} - ${endTime.fullHour()}";
}

enum TypeTimeKeeping {
  off('off', 'Ngày nghỉ'),
  leave('leave', 'Nghỉ'),
  ot('ot', 'Tăng ca'),
  mission('mission', 'Công tác'),
  attendance('attendance', 'Đã chấm công'),
  notAttendance('not_attendance', 'Nghỉ không lí do'),
  error('error_attendance', 'Lỗi chấm công');

  final String key;
  final String title;
  const TypeTimeKeeping(this.key, this.title);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TimeKeepingDetail {
  final IdName employeeId;
  final String resourceCalendarId;
  final String validCheckIn;
  final String validCheckOut;
  final String date;
  final List<Attendance> attendances;
  final List<Plans> leaves;
  final List<Plans> overtimePlans;
  final List<Plans> missionPlans;
  final ColorData color;

  const TimeKeepingDetail(
      {this.employeeId = const IdName(),
      this.resourceCalendarId = '',
      this.validCheckIn = '',
      this.validCheckOut = '',
      this.date = '',
      this.attendances = const [],
      this.leaves = const [],
      this.overtimePlans = const [],
      this.missionPlans = const [],
      this.color = const ColorData(),
      });

  String get validDateDisplay => "${validCheckIn.fullHour()} - ${validCheckOut.fullHour()}";

  factory TimeKeepingDetail.fromJson(Map<String, dynamic> json) => _$TimeKeepingDetailFromJson(json);
  Map<String, dynamic> toJson() => _$TimeKeepingDetailToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Attendance {
  final String checkIn;
  final String checkOut;
  final double lateAttendanceHours;
  final double earlyLeaveHours;
  final int recordId;

  const Attendance(
      {this.checkIn = '',
      this.checkOut = '',
      this.lateAttendanceHours = 0,
      this.earlyLeaveHours = 0,
      this.recordId = -1,
      });

  String get realDateDisplay => "${checkIn.fullHour()} - ${checkOut.fullHour()}";

  factory Attendance.fromJson(Map<String, dynamic> json) => _$AttendanceFromJson(json);
  Map<String, dynamic> toJson() => _$AttendanceToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Plans {
  final int recordId;
  final String name;
  final String startTime;
  final String endTime;
  final int approvalRequestId;
  final String type;

  const Plans(
      {this.recordId = -1,
      this.name = '',
      this.startTime = '',
      this.endTime = '',
      this.approvalRequestId = -1,
      this.type = ''});

  String get realDateDisplay => "${startTime.fullHour()} - ${endTime.fullHour()}";

  factory Plans.fromJson(Map<String, dynamic> json) => _$PlansFromJson(json);
  Map<String, dynamic> toJson() => _$PlansToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ColorData {
  final int attendancePlan;
  final int attendanceActual;
  final int off;
  final int ot;
  final int attendanceError;
  final int bizTrip;
  final int leave;

  const ColorData(
      {this.attendancePlan = -1,
      this.attendanceActual = -1,
      this.off = -1,
      this.ot = -1,
      this.attendanceError = -1,
      this.bizTrip = -1,
      this.leave = -1,
      });

  factory ColorData.fromJson(Map<String, dynamic> json) => _$ColorDataFromJson(json);
  Map<String, dynamic> toJson() => _$ColorDataToJson(this);
}
