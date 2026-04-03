import 'package:json_annotation/json_annotation.dart';

part 'asset_activity_chart_model.g.dart';

/// Root response cho dashboard hoạt động tài sản
@JsonSerializable()
class AssetActivityChartResponse {
  final String? jsonrpc;
  final dynamic id;
  final AssetActivityChartResult? result;

  AssetActivityChartResponse({
    this.jsonrpc,
    this.id,
    this.result,
  });

  factory AssetActivityChartResponse.fromJson(Map<String, dynamic> json) => _$AssetActivityChartResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetActivityChartResponseToJson(this);
}

/// result
@JsonSerializable()
class AssetActivityChartResult {
  final String status;
  final AssetActivityChartData data;

  AssetActivityChartResult({
    required this.status,
    required this.data,
  });

  factory AssetActivityChartResult.fromJson(Map<String, dynamic> json) => _$AssetActivityChartResultFromJson(json);

  Map<String, dynamic> toJson() => _$AssetActivityChartResultToJson(this);
}

/// data
@JsonSerializable()
class AssetActivityChartData {
  @JsonKey(name: 'total_all_months')
  final int totalAllMonths;

  final List<AssetActivityChartItem> items;

  AssetActivityChartData({
    required this.totalAllMonths,
    required this.items,
  });

  factory AssetActivityChartData.fromJson(Map<String, dynamic> json) => _$AssetActivityChartDataFromJson(json);

  Map<String, dynamic> toJson() => _$AssetActivityChartDataToJson(this);
}

/// item theo từng tháng
@JsonSerializable()
class AssetActivityChartItem {
  final String month;
  final int allocation;
  final int transfer;
  final int equipment;

  AssetActivityChartItem({
    required this.month,
    required this.allocation,
    required this.transfer,
    required this.equipment,
  });

  factory AssetActivityChartItem.fromJson(Map<String, dynamic> json) => _$AssetActivityChartItemFromJson(json);

  Map<String, dynamic> toJson() => _$AssetActivityChartItemToJson(this);
}
