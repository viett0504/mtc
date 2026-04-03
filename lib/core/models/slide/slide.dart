import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:json_annotation/json_annotation.dart';

part 'slide.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class SlideChannel {
  final int? id;
  final String? name;
  final IdName? userId;
  final int? membersCount;
  final String? writeDate;

  SlideChannel({
    this.id,
    this.name,
    this.userId,
    this.membersCount,
    this.writeDate,
  });

  factory SlideChannel.fromJson(Map<String, dynamic> json) =>
      _$SlideChannelFromJson(json);

  Map<String, dynamic> toJson() => _$SlideChannelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CourseDetail {
  final int? id;
  final String? name;
  final String? description;
  final String? channelType;
  final String? visibility;
  final String? enroll;
  final dynamic promotedSlideId;
  final List<dynamic>? uploadGroupIds;
  final int? totalViews;
  final int? totalTime;
  final int? totalSlides;
  final int? membersCount;
  final bool? websitePublished;
  final String? websiteUrl;
  final String? imageUrl;
  final DateTime? createDate;
  final DateTime? writeDate;
  final UserMembership? userMembership;
  final List<Category>? categories;

  CourseDetail({
    this.id,
    this.name,
    this.description,
    this.channelType,
    this.visibility,
    this.enroll,
    this.promotedSlideId,
    this.uploadGroupIds,
    this.totalViews,
    this.totalTime,
    this.totalSlides,
    this.membersCount,
    this.websitePublished,
    this.websiteUrl,
    this.imageUrl,
    this.createDate,
    this.writeDate,
    this.userMembership,
    this.categories,
  });

  factory CourseDetail.fromJson(Map<String, dynamic> json) =>
      _$CourseDetailFromJson(json);

  Map<String, dynamic> toJson() => _$CourseDetailToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Category {
  final int? id;
  final String? name;
  final int? sequence;
  final int? lessonsCount;
  final List<Lesson>? lessons;

  Category({
    this.id,
    this.name,
    this.sequence,
    this.lessonsCount,
    this.lessons,
  });

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Lesson {
  final int? id;
  final String? name;
  final String? slideType;
  final int? sequence;
  final bool? websitePublished;
  final bool? isPreview;
  final int? completionTime;
  final int? totalViews;
  final num? videoProgress;
  final String? websiteUrl;
  final String? url;
  final String? imageUrl;
  final UserProgress? userProgress;

  Lesson({
    this.id,
    this.name,
    this.slideType,
    this.sequence,
    this.websitePublished,
    this.isPreview,
    this.completionTime,
    this.totalViews,
    this.websiteUrl,
    this.videoProgress,
    this.url,
    this.imageUrl,
    this.userProgress,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) => _$LessonFromJson(json);

  Map<String, dynamic> toJson() => _$LessonToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class UserProgress {
  final bool? completed;

  UserProgress({
    this.completed,
  });

  factory UserProgress.fromJson(Map<String, dynamic> json) =>
      _$UserProgressFromJson(json);

  Map<String, dynamic> toJson() => _$UserProgressToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ListQuiz {
  final int? id;
  final String? name;
  final String? slideType;
  final List<Quiz>? quiz;
  final SubmissionModel? submission;

  ListQuiz({this.id, this.name, this.slideType, this.quiz, this.submission});

  factory ListQuiz.fromJson(Map<String, dynamic> json) =>
      _$ListQuizFromJson(json);

  Map<String, dynamic> toJson() => _$ListQuizToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class SubmissionModel {
  final int? examsId;
  final double? score;
  final bool? passed;
  final String? startTime;
  final String? submissionDate;
  final bool? autoSubmitted;

  @JsonKey(defaultValue: [])
  final List<int> answerIds;

  SubmissionModel({
    this.examsId,
    this.score,
    this.passed,
    this.startTime,
    this.submissionDate,
    this.autoSubmitted,
    this.answerIds = const [],
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) =>
      _$SubmissionModelFromJson(json);

  Map<String, dynamic> toJson() => _$SubmissionModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class LessonDetail {
  final int? id;
  final String? name;
  final String? slideType;
  final String? description;
  final String? htmlContent;
  final int? sequence;
  final bool? websitePublished;
  final bool? isPreview;
  final int? completionTime;
  final int? totalViews;
  final String? websiteUrl;
  final dynamic imageUrl;
  final String? url;
  final int? channelId;
  final String? channelName;
  final int? categoryId;
  final String? categoryName;
  final DateTime? createDate;
  final DateTime? writeDate;
  final dynamic userProgress;
  final dynamic document;
  final Video? video;
  final dynamic infographic;
  final List<Quiz>? quiz;
  final Statistics? statistics;

  LessonDetail({
    this.id,
    this.name,
    this.slideType,
    this.description,
    this.htmlContent,
    this.sequence,
    this.websitePublished,
    this.isPreview,
    this.completionTime,
    this.totalViews,
    this.websiteUrl,
    this.imageUrl,
    this.url,
    this.channelId,
    this.channelName,
    this.categoryId,
    this.categoryName,
    this.createDate,
    this.writeDate,
    this.userProgress,
    this.document,
    this.video,
    this.infographic,
    this.quiz,
    this.statistics,
  });

  factory LessonDetail.fromJson(Map<String, dynamic> json) =>
      _$LessonDetailFromJson(json);

  Map<String, dynamic> toJson() => _$LessonDetailToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Quiz {
  final int? id;
  final String? question;
  final int? sequence;
  final List<Answer>? answers;
  final Answer? userAnswer;
  int select;

  Quiz({
    this.id,
    this.question,
    this.sequence,
    this.answers,
    this.userAnswer,
    this.select = -1,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) => _$QuizFromJson(json);

  Map<String, dynamic> toJson() => _$QuizToJson(this);
}

@JsonSerializable()
class Answer {
  @JsonKey(name: "id")
  final int? id;
  @JsonKey(name: "text_value")
  final String? textValue;
  @JsonKey(name: "is_correct")
  final bool? isCorrect;
  @JsonKey(name: "comment")
  final String? comment;
  @JsonKey(
      includeFromJson: false,
      includeToJson: false) // 👈 bỏ qua field này khi mapping JSON
  bool select = false; // 👈 có thể thay đổi runtime

  Answer(
      {this.id,
      this.textValue,
      this.isCorrect,
      this.comment,
      this.select = false});

  factory Answer.fromJson(Map<String, dynamic> json) => _$AnswerFromJson(json);

  Map<String, dynamic> toJson() => _$AnswerToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Statistics {
  final int? views;
  final int? completionTime;

  Statistics({
    this.views,
    this.completionTime,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) =>
      _$StatisticsFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticsToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Video {
  final String? videoUrl;
  final String? sourceType;

  Video({
    this.videoUrl,
    this.sourceType,
  });

  factory Video.fromJson(Map<String, dynamic> json) => _$VideoFromJson(json);

  Map<String, dynamic> toJson() => _$VideoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class UserMembership {
  final bool? isMember;
  final bool? completed;

  UserMembership({
    this.isMember,
    this.completed,
  });

  factory UserMembership.fromJson(Map<String, dynamic> json) =>
      _$UserMembershipFromJson(json);

  Map<String, dynamic> toJson() => _$UserMembershipToJson(this);
}
