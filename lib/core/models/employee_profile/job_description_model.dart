import 'package:json_annotation/json_annotation.dart';

part 'job_description_model.g.dart';

@JsonSerializable(createToJson: false)
class JobDescriptionModel {
  JobDescriptionModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final JobDescriptionResult? result;

  factory JobDescriptionModel.fromJson(Map<String, dynamic> json) => _$JobDescriptionModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class JobDescriptionResult {
  JobDescriptionResult({
    required this.success,
    required this.data,
    required this.meta,
  });

  final bool? success;
  final String? data;
  final JobDescriptionMeta? meta;

  factory JobDescriptionResult.fromJson(Map<String, dynamic> json) => _$JobDescriptionResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class JobDescriptionMeta {
  JobDescriptionMeta({
    required this.employeeId,
    required this.employeeName,
  });

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'employee_name')
  final String? employeeName;

  factory JobDescriptionMeta.fromJson(Map<String, dynamic> json) => _$JobDescriptionMetaFromJson(json);

}
