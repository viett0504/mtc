import 'package:json_annotation/json_annotation.dart';

part 'asset_scan_qr_updates.g.dart';

/// REQUEST
@JsonSerializable(fieldRename: FieldRename.snake)
class AssetScanQrRequest {
  final String assetCode;

  AssetScanQrRequest({
    required this.assetCode,
  });

  factory AssetScanQrRequest.fromJson(Map<String, dynamic> json) => _$AssetScanQrRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AssetScanQrRequestToJson(this);
}

/// RESPONSE
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetScanQrResponse {
  final String status;
  final AssetScanQrData data;

  AssetScanQrResponse({
    required this.status,
    required this.data,
  });

  factory AssetScanQrResponse.fromJson(Map<String, dynamic> json) => _$AssetScanQrResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetScanQrResponseToJson(this);
}

/// DATA
@JsonSerializable(fieldRename: FieldRename.snake)
class AssetScanQrData {
  final int? id;
  final String inventoryCode;
  final String inventoryDate;
  final String assetCode;
  final String assetName;
  final String categoryCode;
  final String categoryId;
  @JsonKey(fromJson: _stringFromDynamic)
  final String assetCategoryCode;
  @JsonKey(fromJson: _stringFromDynamic)
  final String assetCategoryId;
  @JsonKey(fromJson: _stringFromDynamic)
  final String assetEmployeeId;
  final String assetDonViSoHuuId;
  final int bookQty;
  final int actualQty;
  final int diffQty;
  @JsonKey(fromJson: _stringFromDynamic)
  final String diffDescription;
  final String state; // lost | active | not_inventoried
  @JsonKey(fromJson: _stringFromDynamic)
  final String note;

  AssetScanQrData({
    required this.id,
    required this.inventoryCode,
    required this.inventoryDate,
    required this.assetCode,
    required this.assetName,
    required this.categoryCode,
    required this.categoryId,
    required this.assetCategoryCode,
    required this.assetCategoryId,
    required this.assetEmployeeId,
    required this.assetDonViSoHuuId,
    required this.bookQty,
    required this.actualQty,
    required this.diffQty,
    required this.diffDescription,
    required this.state,
    required this.note,
  });

  factory AssetScanQrData.fromJson(Map<String, dynamic> json) => _$AssetScanQrDataFromJson(json);

  Map<String, dynamic> toJson() => _$AssetScanQrDataToJson(this);

  // Helper function to convert dynamic (false, null, string) to String
  static String _stringFromDynamic(dynamic value) {
    if (value == null || value == false) {
      return '';
    }
    return value.toString();
  }

  // Computed properties
  bool get hasDiscrepancy => diffQty != 0;

  String get stateDisplayName {
    switch (state) {
      case 'not_inventoried':
        return 'Chưa kiểm kê';
      case 'active':
        return 'Đang hoạt động';
      case 'lost':
        return 'Mất';
      default:
        return state;
    }
  }

  String get fullCategoryName => '$categoryCode - $categoryId';
  String get fullAssetCategoryName => '$assetCategoryCode - $assetCategoryId';

  // Helper getters để hiển thị UI
  String get displayAssetEmployee => assetEmployeeId.isEmpty ? 'Chưa phân công' : assetEmployeeId;

  String get displayNote => note.isEmpty ? 'Không có ghi chú' : note;

  String get displayDiffDescription => diffDescription.isEmpty ? 'Không có mô tả' : diffDescription;

  bool get hasNote => note.isNotEmpty;
  bool get hasDiffDescription => diffDescription.isNotEmpty;
  bool get hasEmployee => assetEmployeeId.isNotEmpty;
}
