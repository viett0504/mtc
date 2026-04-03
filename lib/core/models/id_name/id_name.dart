import 'package:base_getx/utils/resources/read_value_json.dart';
import 'package:json_annotation/json_annotation.dart';
part 'id_name.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class IdName {
  @JsonKey(readValue: readAnyToInt)
  final int id;
  final String? name;
  final String? displayName;
  final String? job;
  final String? department;
  final int? uid;

  const IdName({this.id = -1, this.name = '', this.displayName,this.uid,this.job,this.department});

  const IdName.none(): id = -1, name = '', displayName = '',uid =-1,job='',department='';

  factory IdName.fromJson(Map<String, dynamic> json) => _$IdNameFromJson(json);
  Map<String, dynamic> toJson() => _$IdNameToJson(this);
}