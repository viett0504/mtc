import 'package:json_annotation/json_annotation.dart';

part 'expense_model.g.dart';

@JsonSerializable(createToJson: false)
class ExpenseModel {
  ExpenseModel({
    required this.maintenanceExpense,
  });

  @JsonKey(name: 'maintenance_expense')
  final List<MaintenanceExpense>? maintenanceExpense;

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => _$ExpenseModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class MaintenanceExpense {
  MaintenanceExpense({
    required this.total,
    required this.byLocation,
    required this.systemRegistryId,
    required this.host,
  });

  final int? total;

  @JsonKey(name: 'by_location')
  final List<ByLocation>? byLocation;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? host;

  factory MaintenanceExpense.fromJson(Map<String, dynamic> json) => _$MaintenanceExpenseFromJson(json);

}

@JsonSerializable(createToJson: false)
class ByLocation {
  ByLocation({
    required this.id,
    required this.name,
    required this.amountTotal,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'amount_total')
  final int? amountTotal;

  factory ByLocation.fromJson(Map<String, dynamic> json) => _$ByLocationFromJson(json);

}
