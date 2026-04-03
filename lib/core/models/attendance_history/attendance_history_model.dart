import 'package:json_annotation/json_annotation.dart';

part 'attendance_history_model.g.dart';

@JsonSerializable(createToJson: false)
class AttendanceHistory {
  AttendanceHistory({
    required this.count,
    required this.prev,
    required this.current,
    required this.next,
    required this.totalPages,
    required this.totalRecord,
    required this.result,
  });

  final int? count;
  final dynamic prev;
  final int? current;
  final int? next;

  @JsonKey(name: 'total_pages')
  final int? totalPages;

  @JsonKey(name: 'total_record')
  final int? totalRecord;
  final List<Result>? result;

  factory AttendanceHistory.fromJson(Map<String, dynamic> json) => _$AttendanceHistoryFromJson(json);

}

@JsonSerializable(createToJson: false)
class Result {
  Result({
    required this.id,
    required this.timestamp,
    required this.userId,
    required this.deviceId,
    required this.locationId,
  });

  final int? id;
  final DateTime? timestamp;

  @JsonKey(name: 'user_id')
  final String? userId;

  @JsonKey(name: 'device_id')
  final String? deviceId;

  @JsonKey(name: 'location_id')
  final String? locationId;

  factory Result.fromJson(Map<String, dynamic> json) {
    return Result(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      userId: json['user_id']?['name'],
      deviceId: json['device_id']?['name'],
      locationId: json['location_id']?['name'],
    );
  }
}

@JsonSerializable(createToJson: false)
class Id {
  Id({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory Id.fromJson(Map<String, dynamic> json) => _$IdFromJson(json);

}
