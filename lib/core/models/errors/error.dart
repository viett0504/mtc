import 'package:json_annotation/json_annotation.dart';

part 'error.g.dart';

@JsonSerializable()
class ErrorResponse {
  final String jsonrpc;
  final dynamic id;
  final ErrorDetails error;

  ErrorResponse({
    this.jsonrpc = '2.0',
    this.id,
    required this.error,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    try {
      return _$ErrorResponseFromJson(json);
    } catch (_) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() => _$ErrorResponseToJson(this);
}

@JsonSerializable()
class ErrorDetails {
  final int code;
  final String message;
  final ErrorData data;

  ErrorDetails({
    this.code = 200,
    this.message = '',
    required this.data,
  });

  factory ErrorDetails.fromJson(Map<String, dynamic> json) {
    try {
      return _$ErrorDetailsFromJson(json);
    } catch (e) {
      rethrow;
    }
  }
  Map<String, dynamic> toJson() => _$ErrorDetailsToJson(this);
}

@JsonSerializable()
class ErrorData {
  final String name;
  final ErrorDebug debug;
  final String message;
  final List<String> arguments;
  final Map<String, dynamic>? context;

  ErrorData({
    this.name = '',
    required this.debug,
    this.message = '',
    this.arguments = const [],
    this.context,
  });

  factory ErrorData.fromJson(Map<String, dynamic> json) => _$ErrorDataFromJson(json);
  Map<String, dynamic> toJson() => _$ErrorDataToJson(this);
}

@JsonSerializable()
class ErrorDebug {
  final String traceback;

  ErrorDebug({
    this.traceback = '',
  });

  factory ErrorDebug.fromJson(Map<String, dynamic> json) => _$ErrorDebugFromJson(json);
  Map<String, dynamic> toJson() => _$ErrorDebugToJson(this);
}
