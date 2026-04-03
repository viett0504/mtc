import 'package:json_annotation/json_annotation.dart';

part 'partner_task_model.g.dart';

@JsonSerializable()
class PartnerModel {
  final int id;
  final String name;

  PartnerModel({
    required this.id,
    required this.name,
  });

  factory PartnerModel.fromJson(Map<String, dynamic> json) {
    return PartnerModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => _$PartnerModelToJson(this);
}