import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'assessment_model.g.dart';

@JsonSerializable(createToJson: false)
class AssessmentModel {
  AssessmentModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final AssessmentResult? result;

  factory AssessmentModel.fromJson(Map<String, dynamic> json) => _$AssessmentModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class AssessmentResult {
  AssessmentResult({
    required this.success,
    required this.data,
    required this.meta,
  });

  final bool? success;
  final List<AssessmentDatum>? data;
  final AssessmentMeta? meta;

  factory AssessmentResult.fromJson(Map<String, dynamic> json) => _$AssessmentResultFromJson(json);

}


@JsonSerializable(createToJson: false)
class AssessmentDatum {
  AssessmentDatum({
    required this.id,
    required this.periodName,
    required this.evaluationDate,
    required this.totalScore,
    required this.finalRating,
  });

  final int? id;

  @JsonKey(name: 'period_name')
  final String? periodName;

  @JsonKey(name: 'evaluation_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? evaluationDate;

  @JsonKey(name: 'total_score')
  final double? totalScore;

  @JsonKey(name: 'final_rating')
  final String? finalRating;

  factory AssessmentDatum.fromJson(Map<String, dynamic> json) => _$AssessmentDatumFromJson(json);

}

@JsonSerializable(createToJson: false)
class AssessmentMeta {
  AssessmentMeta({
    required this.employeeId,
    required this.employeeName,
    required this.total,
  });

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'employee_name')
  final String? employeeName;
  final int? total;

  factory AssessmentMeta.fromJson(Map<String, dynamic> json) => _$AssessmentMetaFromJson(json);

}

// AssessmentDetailModel

@JsonSerializable(createToJson: false)
class AssessmentDetailModel {
  AssessmentDetailModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final AssessmentDetailResult? result;

  factory AssessmentDetailModel.fromJson(Map<String, dynamic> json) => _$AssessmentDetailModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class AssessmentDetailResult {
  AssessmentDetailResult({
    required this.success,
    required this.data,
  });

  final bool? success;
  final AssessmentDetailData? data;

  factory AssessmentDetailResult.fromJson(Map<String, dynamic> json) => _$AssessmentDetailResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class AssessmentDetailData {
  AssessmentDetailData({
    required this.id,
    required this.periodName,
    required this.evaluationDate,
    required this.evaluatorName,
    required this.approverName,
    required this.totalScore,
    required this.overallComment,
    required this.finalRating,
    required this.notes,
    required this.lineIds,
  });

  final int? id;

  @JsonKey(name: 'period_name')
  final String? periodName;

  @JsonKey(name: 'evaluation_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)

  final String? evaluationDate;

  @JsonKey(name: 'evaluator_name')
  final String? evaluatorName;

  @JsonKey(name: 'approver_name')
  final String? approverName;

  @JsonKey(name: 'total_score')
  final double? totalScore;

  @JsonKey(name: 'overall_comment')
  final String? overallComment;

  @JsonKey(name: 'final_rating')
  final String? finalRating;
  final String? notes;

  @JsonKey(name: 'line_ids')
  final List<LineId>? lineIds;

  factory AssessmentDetailData.fromJson(Map<String, dynamic> json) => _$AssessmentDetailDataFromJson(json);

}

@JsonSerializable(createToJson: false)
class LineId {
  LineId({
    required this.id,
    required this.criteriaGroup,
    required this.content,
    required this.actualPerf,
    required this.evidence,
    required this.score,
    required this.managerComment,
  });

  final int? id;

  @JsonKey(name: 'criteria_group')
  final String? criteriaGroup;
  final String? content;

  @JsonKey(name: 'actual_perf')
  final String? actualPerf;
  final String? evidence;
  final double? score;

  @JsonKey(name: 'manager_comment')
  final String? managerComment;

  factory LineId.fromJson(Map<String, dynamic> json) => _$LineIdFromJson(json);

}
