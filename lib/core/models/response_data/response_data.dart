import 'package:json_annotation/json_annotation.dart';

part 'response_data.g.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake,
  genericArgumentFactories: true,
)
class ResponseData<T> {
  final String? jsonrpc;
  final int? id;
  final T result;
  final Error? error;

  ResponseData(this.result, {this.jsonrpc, this.id, this.error});

  factory ResponseData.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$ResponseDataFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(T Function(Object? json) toJsonT) =>
      _$ResponseDataToJson(this, toJsonT);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Error {
  final int? code;
  final String? message;
  final ErrorData? data;

  Error({this.code, this.message, this.data});

  factory Error.fromJson(Map<String, dynamic> json) => _$ErrorFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ErrorData {
  final String? name;
  final String? message;

  ErrorData({this.name, this.message});

  factory ErrorData.fromJson(Map<String, dynamic> json) =>
      _$ErrorDataFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorDataToJson(this);
}
