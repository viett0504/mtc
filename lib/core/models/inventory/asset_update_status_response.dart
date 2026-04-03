import 'package:json_annotation/json_annotation.dart';

part 'asset_update_status_response.g.dart';

/// ROOT RESPONSE
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetUpdateStatusResponse {
  final String jsonrpc;
  final dynamic id;
  final AssetUpdateStatusResult result;

  AssetUpdateStatusResponse({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  factory AssetUpdateStatusResponse.fromJson(Map<String, dynamic> json) => _$AssetUpdateStatusResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetUpdateStatusResponseToJson(this);
}

/// RESULT
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetUpdateStatusResult {
  final String status;
  final AssetUpdateStatusData data;

  AssetUpdateStatusResult({
    required this.status,
    required this.data,
  });

  factory AssetUpdateStatusResult.fromJson(Map<String, dynamic> json) => _$AssetUpdateStatusResultFromJson(json);

  Map<String, dynamic> toJson() => _$AssetUpdateStatusResultToJson(this);
}

/// DATA
@JsonSerializable(fieldRename: FieldRename.snake)
class AssetUpdateStatusData {
  @JsonKey(fromJson: _stringFromDynamic)
  final String assetCode;

  @JsonKey(fromJson: _stringFromDynamic)
  final String assetName;

  @JsonKey(fromJson: _stringFromDynamic)
  final String state;

  @JsonKey(fromJson: _intFromDynamic)
  final int imageCount;

  AssetUpdateStatusData({
    required this.assetCode,
    required this.assetName,
    required this.state,
    required this.imageCount,
  });

  factory AssetUpdateStatusData.fromJson(Map<String, dynamic> json) => _$AssetUpdateStatusDataFromJson(json);

  Map<String, dynamic> toJson() => _$AssetUpdateStatusDataToJson(this);

  /// Helper dynamic → String
  static String _stringFromDynamic(dynamic value) {
    if (value == null || value == false) return '';
    return value.toString();
  }

  /// Helper dynamic → int
  static int _intFromDynamic(dynamic value) {
    if (value == null || value == false) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

}
