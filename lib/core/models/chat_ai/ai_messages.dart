import 'package:json_annotation/json_annotation.dart';
part 'ai_messages.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class AIMessage {
  final int id;
  final int authorId;
  final String authorName;
  final String body;
  final String date;

  AIMessage({this.id = 0, this.authorId = 0, this.authorName = '', this.body = '', this.date = ''});

  factory AIMessage.fromJson(Map<String, dynamic> json) => _$AIMessageFromJson(json);
  Map<String, dynamic> toJson() => _$AIMessageToJson(this);
}