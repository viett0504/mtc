import 'package:json_annotation/json_annotation.dart';

part 'asset_inventory_line.g.dart';

/// RESPONSE cho danh sách line items
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventoryLineResponse {
  final String status;
  final String userIs;
  final List<AssetInventoryLine> data;

  AssetInventoryLineResponse({
    required this.status,
    required this.userIs,
    required this.data,
  });

  factory AssetInventoryLineResponse.fromJson(Map<String, dynamic> json) => _$AssetInventoryLineResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventoryLineResponseToJson(this);
}

/// LINE ITEM (Chi tiết tài sản trong phiếu kiểm kê)
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AssetInventoryLine {
  final int id;
  final AssetEquipment equipmentId;
  final AssetEmployee? assetEmployeeId;
  final AssetDonVi assetDonViSoHuuId;
  final String assetCode;
  final String assetName;
  late final String state; // not_inventoried | in_use | lost | damaged | excess | not_found
  final dynamic note;
  final dynamic diffDescription;
  final int bookQty;
  final int actualQty;

  AssetInventoryLine({
    required this.id,
    required this.equipmentId,
    this.assetEmployeeId,
    required this.assetDonViSoHuuId,
    required this.assetCode,
    required this.assetName,
    required this.state,
    this.note,
    this.diffDescription,
    required this.bookQty,
    required this.actualQty,
  });

  factory AssetInventoryLine.fromJson(Map<String, dynamic> json) => _$AssetInventoryLineFromJson(json);

  Map<String, dynamic> toJson() => _$AssetInventoryLineToJson(this);

  // Computed properties
  bool get hasDiscrepancy => bookQty != actualQty;
  int get qtyDifference => actualQty - bookQty;

  String get stateDisplayName {
    switch (state) {
      case 'not_inventoried':
        return 'Chưa kiểm kê';
      case 'in_use':
        return 'Đang sử dụng';
      case 'lost':
        return 'Thất thoát';
      case 'damaged':
        return 'Hỏng';
      case 'excess':
        return 'Thừa';
      case 'not_found':
        return 'Chưa tìm thấy';
      default:
        return state;
    }
  }
}

/// EQUIPMENT (Thiết bị)
@JsonSerializable(fieldRename: FieldRename.snake)
class AssetEquipment {
  final int id;
  final String name;

  AssetEquipment({
    required this.id,
    required this.name,
  });

  factory AssetEquipment.fromJson(Map<String, dynamic> json) => _$AssetEquipmentFromJson(json);

  Map<String, dynamic> toJson() => _$AssetEquipmentToJson(this);
}

/// EMPLOYEE (Người quản lý tài sản)
@JsonSerializable(fieldRename: FieldRename.snake)
class AssetEmployee {
  final int id;
  final String name;

  AssetEmployee({
    required this.id,
    required this.name,
  });

  factory AssetEmployee.fromJson(Map<String, dynamic> json) => _$AssetEmployeeFromJson(json);

  Map<String, dynamic> toJson() => _$AssetEmployeeToJson(this);
}

/// DON VI SO HUU (Đơn vị sở hữu)
@JsonSerializable(fieldRename: FieldRename.snake)
class AssetDonVi {
  final int id;
  final String name;

  AssetDonVi({
    required this.id,
    required this.name,
  });

  factory AssetDonVi.fromJson(Map<String, dynamic> json) => _$AssetDonViFromJson(json);

  Map<String, dynamic> toJson() => _$AssetDonViToJson(this);
}
