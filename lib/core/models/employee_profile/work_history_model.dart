import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'work_history_model.g.dart';

@JsonSerializable(createToJson: false)
class WorkHistory {
  WorkHistory({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final WorkHistoryResult? result;

  factory WorkHistory.fromJson(Map<String, dynamic> json) => _$WorkHistoryFromJson(json);

}

@JsonSerializable(createToJson: false)
class WorkHistoryResult {
  WorkHistoryResult({
    required this.success,
    required this.data,
    required this.meta,
  });

  final bool? success;
  final List<WorkHistoryDatum>? data;
  final WorkHistoryMeta? meta;

  factory WorkHistoryResult.fromJson(Map<String, dynamic> json) => _$WorkHistoryResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class WorkHistoryDatum {
  WorkHistoryDatum({
    required this.id,
    required this.companyName,
    required this.khoiName,
    required this.phongName,
    required this.jobName,
    required this.startDate,
    required this.transferDate,
    required this.officialGrossSalary,
    required this.totalAllowances,
    required this.state,
  });

  final int? id;

  @JsonKey(name: 'company_name')
  final String? companyName;

  @JsonKey(name: 'khoi_name')
  final String? khoiName;

  @JsonKey(name: 'phong_name')
  final String? phongName;

  @JsonKey(name: 'job_name')
  final String? jobName;

  @JsonKey(name: 'start_date',fromJson: stringOrBoolFalseToNullableString,
      toJson: nullableStringToJson)
  final String? startDate;

  @JsonKey(name: 'transfer_date',fromJson: stringOrBoolFalseToNullableString,
      toJson: nullableStringToJson)
  final String? transferDate;

  @JsonKey(name: 'official_gross_salary')
  final int? officialGrossSalary;

  @JsonKey(name: 'total_allowances')
  final int? totalAllowances;
  final String? state;

  factory WorkHistoryDatum.fromJson(Map<String, dynamic> json) => _$WorkHistoryDatumFromJson(json);

}

@JsonSerializable(createToJson: false)
class WorkHistoryMeta {
  WorkHistoryMeta({
    required this.employeeId,
    required this.employeeName,
    required this.total,
  });

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'employee_name')
  final String? employeeName;
  final int? total;

  factory WorkHistoryMeta.fromJson(Map<String, dynamic> json) => _$WorkHistoryMetaFromJson(json);

}
