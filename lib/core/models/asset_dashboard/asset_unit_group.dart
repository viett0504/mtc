// // lib/core/models/asset_dashboard/asset_unit_group_model.dart

// import 'package:base_getx/core/models/asset_dashboard/asset_unit_model.dart';

// class AssetUnitGroup {
//   final int id;
//   final String title;
//   final List<AssetUnit> items;

//   AssetUnitGroup({
//     required this.id,
//     required this.title,
//     required this.items,
//   });

//   factory AssetUnitGroup.fromJson(Map<String, dynamic> json) {
//     return AssetUnitGroup(
//       id: json['id'] as int,
//       title: json['title'] as String,
//       items: (json['item'] as List).map((item) => AssetUnit.fromJson(item)).toList(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'title': title,
//       'item': items.map((item) => item.toJson()).toList(),
//     };
//   }
// }
