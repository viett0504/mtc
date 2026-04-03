import 'package:json_annotation/json_annotation.dart';

part 'leave_type.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class LeaveType {
  final int id;
  final String name;
  final List<List<ApproverId>>? approverIds;

  LeaveType({
    this.id = -1,
    this.name = '',
    this.approverIds,
  });
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is LeaveType && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  factory LeaveType.fromJson(Map<String, dynamic> json) =>
      _$LeaveTypeFromJson(json);

  Map<String, dynamic> toJson() => _$LeaveTypeToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ApproverId {
  final int? id;
  final String? name;

  ApproverId({
    this.id,
    this.name,
  });

  factory ApproverId.fromJson(Map<String, dynamic> json) =>
      _$ApproverIdFromJson(json);

  Map<String, dynamic> toJson() => _$ApproverIdToJson(this);
}
