import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/attendance_history/attendance_history_model.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class AttendanceHistoryRepo {
  static AttendanceHistoryRepo get call => Injection.locator<AttendanceHistoryRepo>();

  Future<AttendanceHistory?> attendanceHistory({
    int page = 1,
    int size = 20,
    int employeeId = 62837, // Tùy chọn, mặc định là 62837
  }) async {
    var userID = UserRepository.call.userId;
    final response = await ApiService.call().listAttendance({
      'query': '{id,timestamp,user_id{id,name},device_id{id,name},location_id{id,name}}',
      'filter': '[["employee_id","=",$userID]]',
      'page': page,
      'page_size': size,
    });

    if (response == null) return null;

    return AttendanceHistory.fromJson(response);
  }
}
