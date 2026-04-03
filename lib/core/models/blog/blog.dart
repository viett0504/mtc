import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blog.g.dart';

/// Thông tin chi tiết 1 bài viết
@JsonSerializable(fieldRename: FieldRename.snake)
class Blog {
  final int? id;
  final IdName? blogId;
  final String? name;
  final String? subtitle;
  final List<dynamic>? tagIds;
  final IdName? authorId;
  final bool? active;
  final bool? isPublished;
  final String? content;
  final bool? isVideo;
  final String? bgImage;
  final DateTime? postDate;
  final String? websiteUrl;

  Blog({
    this.id,
    this.blogId,
    this.name,
    this.subtitle,
    this.tagIds,
    this.authorId,
    this.active,
    this.isPublished,
    this.content,
    this.isVideo,
    this.bgImage,
    this.postDate,
    this.websiteUrl,
  });

  factory Blog.fromJson(Map<String, dynamic> json) => _$BlogFromJson(json);

  Map<String, dynamic> toJson() => _$BlogToJson(this);
}

/// Dữ liệu phản hồi cho API feed blog (danh sách bài viết)
@JsonSerializable(fieldRename: FieldRename.snake)
class BlogFeedResponse {
  final BlogCategory? category;
  final int? page;
  final int? perPage;
  final int? totalPosts;
  final int? totalPages;
  final List<BlogFeedPost>? posts;

  BlogFeedResponse({
    this.category,
    this.page,
    this.perPage,
    this.totalPosts,
    this.totalPages,
    this.posts,
  });

  factory BlogFeedResponse.fromJson(Map<String, dynamic> json) => _$BlogFeedResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BlogFeedResponseToJson(this);
}

/// Danh mục bài viết
@JsonSerializable(fieldRename: FieldRename.snake)
class BlogCategory {
  final int? id;
  final String? slug;
  final String? name;

  BlogCategory({
    this.id,
    this.slug,
    this.name,
  });

  factory BlogCategory.fromJson(Map<String, dynamic> json) => _$BlogCategoryFromJson(json);

  Map<String, dynamic> toJson() => _$BlogCategoryToJson(this);
}

/// Bài viết trong danh sách (feed)
@JsonSerializable(fieldRename: FieldRename.snake)
class BlogFeedPost {
  final int? id;
  final String? title;
  final String? url;
  final BlogImage? featuredImage;

  BlogFeedPost({
    this.id,
    this.title,
    this.url,
    this.featuredImage,
  });

  factory BlogFeedPost.fromJson(Map<String, dynamic> json) => _$BlogFeedPostFromJson(json);

  Map<String, dynamic> toJson() => _$BlogFeedPostToJson(this);
}

/// Ảnh đại diện bài viết
@JsonSerializable(fieldRename: FieldRename.snake)
class BlogImage {
  final String? small;
  final String? medium;
  final String? origin;

  BlogImage({
    this.small,
    this.medium,
    this.origin,
  });

  factory BlogImage.fromJson(Map<String, dynamic> json) => _$BlogImageFromJson(json);

  Map<String, dynamic> toJson() => _$BlogImageToJson(this);
}
