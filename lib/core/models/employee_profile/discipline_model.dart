
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'discipline_model.g.dart';


@JsonSerializable(createToJson: false)
class DisciplineModel {
  DisciplineModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final DisciplineResult? result;

  factory DisciplineModel.fromJson(Map<String, dynamic> json) => _$DisciplineModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class DisciplineResult {
  DisciplineResult({
    required this.success,
    required this.data,
    required this.meta,
  });

  final bool? success;
  final List<DisciplineDatum>? data;
  final DisciplineMeta? meta;

  factory DisciplineResult.fromJson(Map<String, dynamic> json) => _$DisciplineResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class DisciplineDatum {
  DisciplineDatum({
    required this.id,
    required this.violationDate,
    required this.decisionDate,
    required this.violationGroup,
    required this.violationContent,
    required this.penaltyAmount,
    required this.rewardDeductionPercent,
    required this.rewardDeductionMonths,
  });

  final int? id;

  @JsonKey(name: 'violation_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? violationDate;

  @JsonKey(name: 'decision_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? decisionDate;

  @JsonKey(name: 'violation_group')
  final String? violationGroup;

  @JsonKey(name: 'violation_content')
  final String? violationContent;

  @JsonKey(name: 'penalty_amount')
  final int? penaltyAmount;

  @JsonKey(name: 'reward_deduction_percent')
  final int? rewardDeductionPercent;

  @JsonKey(name: 'reward_deduction_months')
  final int? rewardDeductionMonths;

  factory DisciplineDatum.fromJson(Map<String, dynamic> json) => _$DisciplineDatumFromJson(json);

}

@JsonSerializable(createToJson: false)
class DisciplineMeta {
  DisciplineMeta({
    required this.employeeId,
    required this.employeeName,
    required this.total,
  });

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'employee_name')
  final String? employeeName;
  final int? total;

  factory DisciplineMeta.fromJson(Map<String, dynamic> json) => _$DisciplineMetaFromJson(json);

}


@JsonSerializable(createToJson: false)
class DisciplineDetailModel {
  DisciplineDetailModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final String? id;
  final DisciplineDetailResult? result;

  factory DisciplineDetailModel.fromJson(Map<String, dynamic> json) => _$DisciplineDetailModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class DisciplineDetailResult {
  DisciplineDetailResult({
    required this.success,
    required this.data,
  });

  final bool? success;
  final DisciplineDetailData? data;

  factory DisciplineDetailResult.fromJson(Map<String, dynamic> json) => _$DisciplineDetailResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class DisciplineDetailData {
  DisciplineDetailData({
    required this.id,
    required this.employeeName,
    required this.employeeCode,
    required this.violationDate,
    required this.decisionDate,
    required this.violationGroup,
    required this.violationContent,
    required this.actionOptionId,
    required this.disciplinaryCommittee,
    required this.penaltyAmount,
    required this.rewardDeductionPercent,
    required this.rewardDeductionMonths,
    required this.compensationAmount,
    required this.notes,
    required this.approver,
  });

  final int? id;

  @JsonKey(name: 'employee_name')
  final String? employeeName;

  @JsonKey(name: 'employee_code')
  final String? employeeCode;

  @JsonKey(name: 'violation_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? violationDate;

  @JsonKey(name: 'decision_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? decisionDate;

  @JsonKey(name: 'violation_group')
  final String? violationGroup;

  @JsonKey(name: 'violation_content')
  final String? violationContent;

  @JsonKey(name: 'action_option_id')
  final String? actionOptionId;

  @JsonKey(name: 'disciplinary_committee')
  final String? disciplinaryCommittee;

  @JsonKey(name: 'penalty_amount')
  final int? penaltyAmount;

  @JsonKey(name: 'reward_deduction_percent')
  final int? rewardDeductionPercent;

  @JsonKey(name: 'reward_deduction_months')
  final int? rewardDeductionMonths;

  @JsonKey(name: 'compensation_amount')
  final int? compensationAmount;
  final String? notes;
  final String? approver;

  factory DisciplineDetailData.fromJson(Map<String, dynamic> json) => _$DisciplineDetailDataFromJson(json);

}