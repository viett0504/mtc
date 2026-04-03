import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'extract_profile_model.g.dart';

@JsonSerializable(createToJson: false)
class ExtractProfileModel {
  ExtractProfileModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final ExtractProfileResult? result;

  factory ExtractProfileModel.fromJson(Map<String, dynamic> json) => _$ExtractProfileModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class ExtractProfileResult {
  ExtractProfileResult({
    required this.success,
    required this.data,
    required this.meta,
  });

  final bool? success;
  final ExtractProfileDatum? data;
  final ExtractProfileMeta? meta;

  factory ExtractProfileResult.fromJson(Map<String, dynamic> json) => _$ExtractProfileResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class ExtractProfileDatum {
  ExtractProfileDatum({
    required this.companyName,
    required this.khoiName,
    required this.phongName,
    required this.parentPublicName,
    required this.stateName,
    required this.genderName,
    required this.birthday,
    required this.maritalName,
    required this.regularAddress,
    required this.currentAddress,
    required this.identificationId,
    required this.placeIdentification,
    required this.degree,
    required this.studySchool,
    required this.studyField,
    required this.contractType,
    required this.seniorityChar,
    required this.historyBefore,
    required this.contractDateStart,
    required this.contractDateEnd,
  });

  @JsonKey(name: 'company_name')
  final String? companyName;

  @JsonKey(name: 'khoi_name')
  final String? khoiName;

  @JsonKey(name: 'phong_name')
  final String? phongName;

  @JsonKey(name: 'parent_public_name')
  final String? parentPublicName;

  @JsonKey(name: 'state_name')
  final String? stateName;

  @JsonKey(name: 'gender_name')
  final String? genderName;
  final String? birthday;

  @JsonKey(name: 'marital_name')
  final String? maritalName;

  @JsonKey(name: 'regular_address')
  final String? regularAddress;

  @JsonKey(name: 'current_address')
  final String? currentAddress;

  @JsonKey(name: 'identification_id')
  final String? identificationId;

  @JsonKey(name: 'place_identification')
  final String? placeIdentification;
  final String? degree;

  @JsonKey(name: 'study_school')
  final String? studySchool;

  @JsonKey(name: 'study_field')
  final String? studyField;

  @JsonKey(name: 'contract_type')
  final String? contractType;

  @JsonKey(name: 'seniority_char')
  final String? seniorityChar;

  @JsonKey(name: 'history_before')
  final String? historyBefore;

  @JsonKey(name: 'contract_date_start',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? contractDateStart;

  @JsonKey(name: 'contract_date_end',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? contractDateEnd;

  factory ExtractProfileDatum.fromJson(Map<String, dynamic> json) => _$ExtractProfileDatumFromJson(json);
}

@JsonSerializable(createToJson: false)
class ExtractProfileMeta {
  ExtractProfileMeta({
    required this.employeeId,
    required this.employeeName,
  });

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'employee_name')
  final String? employeeName;

  factory ExtractProfileMeta.fromJson(Map<String, dynamic> json) => _$ExtractProfileMetaFromJson(json);

}
