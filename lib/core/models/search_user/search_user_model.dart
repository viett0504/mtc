import 'package:json_annotation/json_annotation.dart';

part 'search_user_model.g.dart';

@JsonSerializable(createToJson: false)
class SearchUser {
  SearchUser({
    required this.userIds,
  });

  @JsonKey(name: 'user_ids')
  final List<UserId>? userIds;

  factory SearchUser.fromJson(Map<String, dynamic> json) =>
      _$SearchUserFromJson(json);
}

@JsonSerializable(createToJson: false)
class UserId {
  UserId({
    required this.id,
    required this.name,
    this.login,
    this.jobTitle,
  });

  final int? id;
  final String? name;
  final String? login;

  @JsonKey(name: 'job_title')
  final dynamic jobTitle;

  factory UserId.fromJson(Map<String, dynamic> json) => _$UserIdFromJson(json);
}
