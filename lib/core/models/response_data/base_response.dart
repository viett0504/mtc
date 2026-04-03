import 'package:json_annotation/json_annotation.dart';

part 'base_response.g.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake,
  genericArgumentFactories: true,
)
class BaseResponse<T> {
  final int code;
  final String? message;
  final T? data;

  BaseResponse({
    required this.code,
    this.message,
    this.data,
  });

  factory BaseResponse.fromJson(
      Map<String, dynamic> json,
      T Function(Object? json) fromJsonT,
      ) =>
      _$BaseResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(
      T Function(Object? value) toJsonT,
      ) =>
      _$BaseResponseToJson(this, toJsonT);
}
