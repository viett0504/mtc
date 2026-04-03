import 'package:json_annotation/json_annotation.dart';

part 'user_task_model.g.dart';

@JsonSerializable()
class UserTaskModel {
  final int id;
  final String name;

  @JsonKey(name: 'login')
  final String? login;

  @JsonKey(name: 'job_title')
  final String? jobTitle;

  UserTaskModel({
    required this.id,
    required this.name,
    required this.login,
    this.jobTitle,
  });

  factory UserTaskModel.fromJson(Map<String, dynamic> json) {
    return UserTaskModel(
      id: json['id'] as int,
      name: json['name'] as String,
      login: json['login'] as String?,
      jobTitle: _parseJobTitle(json['job_title']),
    );
  }

  static String? _parseJobTitle(dynamic value) {
    if (value == null || value == false) {
      return null;
    }
    if (value is String) {
      return value;
    }
    return null;
  }

  Map<String, dynamic> toJson() => _$UserTaskModelToJson(this);
}
