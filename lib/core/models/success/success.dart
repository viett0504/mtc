import 'package:json_annotation/json_annotation.dart';

part 'success.g.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake,
  genericArgumentFactories: true,
)
class Success<T> {
  final bool? success;
  final T? data;
  final String? error;
  final String? message;

  Success({
    this.success,
    this.data,
    this.error,
    this.message,
  });

  factory Success.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$SuccessFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(T Function(Object? json) toJsonT) =>
      _$SuccessToJson(this, toJsonT);
}
