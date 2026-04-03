class WorkLog {
  final String attendanceType;
  final String checkIn;
  final String checkOut;
  final String color;

  WorkLog({
    required this.attendanceType,
    required this.checkIn,
    required this.checkOut,
    required this.color,
  });

  factory WorkLog.fromJson(Map<String, dynamic> json) {
    return WorkLog(
      attendanceType: json['attendance_type'] ?? '',
      checkIn: json['check_in'] ?? '',
      checkOut: json['check_out'] ?? '',
      color: json['color'] ?? '',
    );
  }
}
