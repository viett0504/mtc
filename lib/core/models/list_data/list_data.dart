import 'package:json_annotation/json_annotation.dart';

part 'list_data.g.dart';

@JsonSerializable(
    fieldRename: FieldRename.snake, genericArgumentFactories: true)
class ListData<T> {
  final int count;
  final int? prev;
  final int current;
  final int? next;
  final int totalPages;
  final int? totalRecord;
  final List<T> result;

  ListData(
      {this.count = 0,
      this.prev,
      this.current = 1,
      this.next,
      this.totalPages = 1,
      this.result = const [], this.totalRecord});

  factory ListData.fromJson(
          Map<String, dynamic> json, T Function(Object? json) fromJsonT) =>
      _$ListDataFromJson(json, fromJsonT);


  Map<String, dynamic> toJson(T Function(Object? json) toJsonT) =>
      _$ListDataToJson(this, toJsonT);
}
