import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_date_data.dart';

class AttendanceResponse {
  final Map<String, AttendanceDateModel> result;

  AttendanceResponse({required this.result});

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    final rawResult = json['result'] as Map<String, dynamic>;
    final parsedResult = rawResult.map(
          (date, value) => MapEntry(date, AttendanceDateModel.fromJson(value)),
    );
    return AttendanceResponse(result: parsedResult);
  }
}
