import 'package:json_annotation/json_annotation.dart';

part 'add_assets_model.g.dart';

@JsonSerializable()
class AssetModel {

  @JsonKey(name: 'asset_code')
  final String assetCode;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'don_vi_so_huu_name')
  final String donViSoHuuId;

  @JsonKey(name: 'location_id')
  final int locationId;

  @JsonKey(name: 'x_tongtrongluong')
  final String xTongTrongLuong;

  @JsonKey(name: 'x_congsuatKW')
  final String xCongSuatKW;

  @JsonKey(name: 'x_thetichthungxegaumaym3')
  final String xTheTichThungXeGauMay;

  @JsonKey(name: 'x_chieusaulokhoanmm')
  final String xChieuSauLoKhoan;

  @JsonKey(name: 'x_chieucaodolonnhatmm')
  final String xChieuCaoLonNhat;

  @JsonKey(name: 'nam_san_xuat')
  final String namSanXuat;

  @JsonKey(name: 'insurance_partne_id')
  final String insurancePartnerId;

  @JsonKey(name: 'insurance_contract_number')
  final String insuranceContractNumber;

  @JsonKey(name: 'insurance_start_date')
  final String insuranceStartDate;

  @JsonKey(name: 'insurance_end_date')
  final String insuranceEndDate;

  @JsonKey(name: 'registration_issuing_authority')
  final String registrationIssuingAuthority;

  @JsonKey(name: 'resgister_number')
  final String registerNumber;

  @JsonKey(name: 'registration_issue_date')
  final String registrationIssueDate;

  @JsonKey(name: 'registration_expiry_date')
  final String registrationExpiryDate;

  AssetModel({
    required this.assetCode,
    required this.name,
    required this.donViSoHuuId,
    required this.locationId,
    required this.xTongTrongLuong,
    required this.xCongSuatKW,
    required this.xTheTichThungXeGauMay,
    required this.xChieuSauLoKhoan,
    required this.xChieuCaoLonNhat,
    required this.namSanXuat,
    required this.insurancePartnerId,
    required this.insuranceContractNumber,
    required this.insuranceStartDate,
    required this.insuranceEndDate,
    required this.registrationIssuingAuthority,
    required this.registerNumber,
    required this.registrationIssueDate,
    required this.registrationExpiryDate,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) =>
      _$AssetModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssetModelToJson(this);
}
