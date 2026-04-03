// human_resource_model.dart
import 'dart:ui';

class MenuItemModel {
  final String title;
  final String iconPath;
  final VoidCallback onTap; 
  final bool Function()? shouldShow;

  MenuItemModel({
    required this.title,
    required this.iconPath,
    required this.onTap,
    this.shouldShow,
  });
}

class MenuSectionModel {
  final String title;
  final List<MenuItemModel> items;

  MenuSectionModel({
    required this.title,
    required this.items,
  });
}
