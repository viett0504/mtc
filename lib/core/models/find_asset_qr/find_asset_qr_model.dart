import 'package:json_annotation/json_annotation.dart';

part 'find_asset_qr_model.g.dart';

@JsonSerializable()
class FindAssetQr {
  @JsonKey(name: 'qr_code')
  final String qrCode;

  FindAssetQr({
    required this.qrCode,
  });

  factory FindAssetQr.fromJson(Map<String, dynamic> json) =>
      _$FindAssetQrFromJson(json);

  Map<String, dynamic> toJson() => _$FindAssetQrToJson(this);
}
