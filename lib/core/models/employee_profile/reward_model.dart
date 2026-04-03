
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'reward_model.g.dart';


@JsonSerializable(createToJson: false)
class RewardModel {
  RewardModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final RewardResult? result;

  factory RewardModel.fromJson(Map<String, dynamic> json) => _$RewardModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class RewardResult {
  RewardResult({
    required this.success,
    required this.data,
    required this.meta,
  });

  final bool? success;
  final List<RewardDatum>? data;
  final RewardMeta? meta;

  factory RewardResult.fromJson(Map<String, dynamic> json) => _$RewardResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class RewardDatum {
  RewardDatum({
    required this.id,
    required this.rewardDate,
    required this.decisionDate,
    required this.rewardGroup,
    required this.rewardDescription,
    required this.rewardMethod,
    required this.rewardAmount,
  });

  final int? id;

  @JsonKey(name: 'reward_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? rewardDate;

  @JsonKey(name: 'decision_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? decisionDate;

  @JsonKey(name: 'reward_group')
  final String? rewardGroup;

  @JsonKey(
    name: 'reward_description',
    fromJson: _stringFromBoolOrString,
  )
  final String? rewardDescription;

  static String? _stringFromBoolOrString(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v == false ? null : 'true'; // thường backend chỉ trả false => coi như null
    if (v is String) return v.trim().isEmpty ? null : v.trim();
    return v.toString();
  }

  @JsonKey(name: 'reward_method')
  final String? rewardMethod;

  @JsonKey(name: 'reward_amount')
  final int? rewardAmount;

  factory RewardDatum.fromJson(Map<String, dynamic> json) => _$RewardDatumFromJson(json);

}

@JsonSerializable(createToJson: false)
class RewardMeta {
  RewardMeta({
    required this.employeeId,
    required this.employeeName,
    required this.total,
  });

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'employee_name')
  final String? employeeName;
  final int? total;

  factory RewardMeta.fromJson(Map<String, dynamic> json) => _$RewardMetaFromJson(json);

}


@JsonSerializable(createToJson: false)
class RewardDetailModel {
  RewardDetailModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final String? id;
  final RewardDetailResult? result;

  factory RewardDetailModel.fromJson(Map<String, dynamic> json) => _$RewardDetailModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class RewardDetailResult {
  RewardDetailResult({
    required this.success,
    required this.data,
  });

  final bool? success;
  final RewardDetailData? data;

  factory RewardDetailResult.fromJson(Map<String, dynamic> json) => _$RewardDetailResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class RewardDetailData {
  RewardDetailData({
    required this.id,
    required this.employeeName,
    required this.employeeCode,
    required this.rewardDate,
    required this.decisionDate,
    required this.rewardGroup,
    required this.rewardDescription,
    required this.rewardMethod,
    required this.rewardAmount,
    required this.notes,
    required this.approver, this.disciplinaryCommittee,
  });

  final int? id;

  @JsonKey(name: 'employee_name')
  final String? employeeName;

  @JsonKey(name: 'employee_code')
  final String? employeeCode;

  @JsonKey(name: 'reward_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? rewardDate;

  @JsonKey(name: 'decision_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? decisionDate;

  @JsonKey(name: 'reward_group')
  final String? rewardGroup;

  @JsonKey(name: 'disciplinary_committee')
  final String? disciplinaryCommittee;

  @JsonKey(name: 'reward_description')
  final String? rewardDescription;

  @JsonKey(name: 'reward_method')
  final String? rewardMethod;

  @JsonKey(name: 'reward_amount')
  final double? rewardAmount;
  final String? notes;
  final String? approver;

  factory RewardDetailData.fromJson(Map<String, dynamic> json) => _$RewardDetailDataFromJson(json);

}
