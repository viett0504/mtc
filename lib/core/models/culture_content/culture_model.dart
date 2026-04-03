import 'package:json_annotation/json_annotation.dart';

part 'culture_model.g.dart';

@JsonSerializable(createToJson: false)
class CultureModel {
  CultureModel({
    required this.total,
    required this.categories,
  });

  final int? total;
  final List<Category>? categories;

  factory CultureModel.fromJson(Map<String, dynamic> json) => _$CultureModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class Category {
  Category({
    required this.id,
    required this.slug,
    required this.name,
    required this.count,
  });

  final int? id;
  final String? slug;
  final String? name;
  final int? count;

  factory Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);

}
