import 'package:json_annotation/json_annotation.dart';

enum AssetStatus {
  @JsonValue('maintenance')
  maintenance,
  @JsonValue('repair')
  repair,
  @JsonValue('in_use')
  inUse,
  @JsonValue('warranty')
  warranty,
  @JsonValue('in_stock')
  inStock,
  @JsonValue('pending_liquidation')
  pendingLiquidation,
  @JsonValue('liquidated')
  liquidated,
  @JsonValue('lost')
  lost,
  @JsonValue('damaged')
  damaged,
}

extension AssetStatusExt on AssetStatus {
  String getName() {
    switch (this) {
      case AssetStatus.maintenance:
        return "Bảo dưỡng định kỳ";
      case AssetStatus.repair:
        return "Sửa chữa";
      case AssetStatus.inUse:
        return "Đang sử dụng";
      case AssetStatus.inStock:
        return "Chưa sử dụng/Tồn kho";
      case AssetStatus.warranty:
        return "Đi bảo hành";
      case AssetStatus.pendingLiquidation:
        return "Chờ thanh lý";
      case AssetStatus.liquidated:
        return "Đã thanh lý";
      case AssetStatus.lost:
        return "Thất lạc";
      case AssetStatus.damaged:
        return "Hỏng";
    }
  }
}