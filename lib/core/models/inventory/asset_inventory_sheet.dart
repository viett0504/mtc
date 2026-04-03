import 'package:json_annotation/json_annotation.dart';

part 'asset_inventory_sheet.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventorySheetRequest {
  final AssetInventorySheetParams params;

  AssetInventorySheetRequest({
    required this.params,
  });

  factory AssetInventorySheetRequest.fromJson(Map<String, dynamic> json) => _$AssetInventorySheetRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventorySheetRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventorySheetParams {
  final String externalCode;
  final AssetInventoryFilter filters;
  final int page;
  final int pageSize;

  AssetInventorySheetParams({
    required this.externalCode,
    required this.filters,
    required this.page,
    required this.pageSize,
  });

  factory AssetInventorySheetParams.fromJson(Map<String, dynamic> json) => _$AssetInventorySheetParamsFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventorySheetParamsToJson(this);
}

/// FILTER
@JsonSerializable(fieldRename: FieldRename.snake)
class AssetInventoryFilter {
  final String? startDate;
  final String? endDate;
  final String? state; // draft | in_progress | submitted | approved

  AssetInventoryFilter({
    this.startDate,
    this.endDate,
    this.state,
  });

  factory AssetInventoryFilter.fromJson(Map<String, dynamic> json) => _$AssetInventoryFilterFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventoryFilterToJson(this);
}

/// RESPONSE
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventorySheetResponse {
  final String status;
  final String? userIs;
  final List<AssetInventorySheet> data;
  final Pagination pagination;

  AssetInventorySheetResponse({
    required this.status,
    this.userIs,
    required this.data,
    required this.pagination,
  });

  factory AssetInventorySheetResponse.fromJson(Map<String, dynamic> json) =>
      _$AssetInventorySheetResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventorySheetResponseToJson(this);
}

/// ITEM (phiếu kiểm kê)
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventorySheet {
  final int id;
  final String name;
  final String startDate;
  final String endDate;
  final String createDate;
  final String state;
  final InventoryUser? userId;

  AssetInventorySheet({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.createDate,
    required this.state,
    this.userId,
  });

  factory AssetInventorySheet.fromJson(Map<String, dynamic> json) => _$AssetInventorySheetFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventorySheetToJson(this);
}

/// USER
@JsonSerializable(fieldRename: FieldRename.snake)
class InventoryUser {
  final int? id;
  final String? name;

  InventoryUser({
    this.id,
    this.name,
  });

  factory InventoryUser.fromJson(Map<String, dynamic> json) => _$InventoryUserFromJson(json);

  Map<String, dynamic> toJson() => _$InventoryUserToJson(this);
}

/// PAGINATION
@JsonSerializable(fieldRename: FieldRename.snake)
class Pagination {
  final int totalRecords;
  final int totalPages;
  final int currentPage;
  final int nextPage;
  final int prevPage;
  final int pageSize;

  Pagination({
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
    required this.nextPage,
    required this.prevPage,
    required this.pageSize,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => _$PaginationFromJson(json);

  Map<String, dynamic> toJson() => _$PaginationToJson(this);
}

/// DETAIL RESPONSE
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventorySheetDetailResponse {
  final String status;
  final AssetInventorySheetDetail data;

  AssetInventorySheetDetailResponse({
    required this.status,
    required this.data,
  });

  factory AssetInventorySheetDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$AssetInventorySheetDetailResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventorySheetDetailResponseToJson(this);
}

/// DETAIL DATA (Chi tiết phiếu kiểm kê)
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventorySheetDetail {
  final int id;
  final String name;
  final String startDate;
  final String endDate;
  final String createDate;
  final String? approveDate;
  final String state;
  final String? inventoryMethod;
  final InventoryUser? userId;
  final InventoryUser? approveUserId;
  final InventoryType inventoryTypeId;
  final ProjectUnitId projectUnitId;
  final List<InventoryMessage> messages;
  final bool directorId;

  AssetInventorySheetDetail({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.createDate,
    this.approveDate,
    required this.state,
    this.inventoryMethod,
    required this.userId,
    this.approveUserId,
    required this.inventoryTypeId,
    required this.messages, required this.directorId, required this.projectUnitId,
  });

  factory AssetInventorySheetDetail.fromJson(Map<String, dynamic> json) => _$AssetInventorySheetDetailFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventorySheetDetailToJson(this);
}

/// INVENTORY TYPE (Loại kiểm kê)
@JsonSerializable(fieldRename: FieldRename.snake)
class InventoryType {
  final int? id;
  final String? name;

  InventoryType({
    this.id,
    this.name,
  });

  factory InventoryType.fromJson(Map<String, dynamic> json) => _$InventoryTypeFromJson(json);

  Map<String, dynamic> toJson() => _$InventoryTypeToJson(this);
}

/// INVENTORY MESSAGE (Lịch sử/Timeline)
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class InventoryMessage {
  final int id;
  final dynamic subject; // có thể null hoặc string
  final String date;
  final String body;
  final dynamic mailActivityTypeId; // có thể null
  final MessageSubtype subtypeId;
  final MessageAuthor authorId;

  InventoryMessage({
    required this.id,
    this.subject,
    required this.date,
    required this.body,
    this.mailActivityTypeId,
    required this.subtypeId,
    required this.authorId,
  });

  factory InventoryMessage.fromJson(Map<String, dynamic> json) => _$InventoryMessageFromJson(json);

  Map<String, dynamic> toJson() => _$InventoryMessageToJson(this);
}

/// MESSAGE SUBTYPE
@JsonSerializable(fieldRename: FieldRename.snake)
class MessageSubtype {
  final int id;
  final String name;

  MessageSubtype({
    required this.id,
    required this.name,
  });

  factory MessageSubtype.fromJson(Map<String, dynamic> json) => _$MessageSubtypeFromJson(json);

  Map<String, dynamic> toJson() => _$MessageSubtypeToJson(this);
}
@JsonSerializable(fieldRename: FieldRename.snake)
class ProjectUnitId {
  final int id;
  final String name;

  ProjectUnitId({
    required this.id,
    required this.name,
  });

  factory ProjectUnitId.fromJson(Map<String, dynamic> json) => _$ProjectUnitIdFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectUnitIdToJson(this);
}

/// MESSAGE AUTHOR (Người tạo message)
@JsonSerializable(fieldRename: FieldRename.snake)
class MessageAuthor {
  final int id;
  final String name;

  MessageAuthor({
    required this.id,
    required this.name,
  });

  factory MessageAuthor.fromJson(Map<String, dynamic> json) => _$MessageAuthorFromJson(json);

  Map<String, dynamic> toJson() => _$MessageAuthorToJson(this);
}
