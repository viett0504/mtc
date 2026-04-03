import 'package:base_getx/core/models/time_keeping/time_keeping_v2/work_shift.dart';

class AttendanceDateModel {
  final List<WorkShift> work;
  final List<dynamic> ot; // bạn có thể định nghĩa model nếu `ot` có dữ liệu

  AttendanceDateModel({required this.work, required this.ot});

  factory AttendanceDateModel.fromJson(Map<String, dynamic> json) {
    return AttendanceDateModel(
      work: (json['work'] as List<dynamic>)
          .map((e) => WorkShift.fromJson(e))
          .toList(),
      ot: json['ot'] ?? [],
    );
  }
}
