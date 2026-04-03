import 'package:base_getx/core/models/business/business_v2/business_trip_type.dart';

class BusinessTripCategory {
  final int id;
  final String name;
  final bool isBusinessTrip;
  final bool isTraining;
  final bool isWfh;
  final List<BusinessTripType> businessTripTypeIds;

  BusinessTripCategory({
    required this.id,
    required this.name,
    required this.isBusinessTrip,
    required this.isTraining,
    required this.isWfh,
    required this.businessTripTypeIds,
  });

  factory BusinessTripCategory.fromJson(Map<String, dynamic> json) {
    return BusinessTripCategory(
      id: json['id'],
      name: json['name'],
      isBusinessTrip: json['is_business_trip'],
      isTraining: json['is_training'],
      isWfh: json['is_wfh'],
      businessTripTypeIds: (json['business_trip_type_ids'] as List<dynamic>)
          .map((e) => BusinessTripType.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
