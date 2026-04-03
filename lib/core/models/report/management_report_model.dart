import 'package:json_annotation/json_annotation.dart';

part 'management_report_model.g.dart';

class ParentIdConverter implements JsonConverter<int?, dynamic> {
  const ParentIdConverter();

  @override
  int? fromJson(dynamic json) {
    if (json is int) return json;
    if (json == false || json == null) return null;
    return null;
  }

  @override
  dynamic toJson(int? object) => object;
}

@JsonSerializable(
  createToJson: false,
  createFactory: true,
)
class Detail {
  Detail({
    required this.id,
    required this.parentId,
    required this.name,
    required this.code,
    required this.nowValue,
    required this.lastValue,
    required this.diff,
    required this.children,
  });

  final int? id;

  @JsonKey(name: 'parent_id')
  @ParentIdConverter()
  final int? parentId;

  final String? name;
  final String? code;

  @JsonKey(name: 'now_value')
  final double? nowValue;

  @JsonKey(name: 'last_value')
  final double? lastValue;

  final double? diff;

  @JsonKey(name: 'children')
  final List<Detail>? children;

  factory Detail.fromJson(Map<String, dynamic> json) => _$DetailFromJson(json);
}
