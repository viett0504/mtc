import 'package:flutter/material.dart';

// Model cho menu item
class MenuItemConfig {
  final IconData? icon;
  final String? iconPath;
  final String title;
  final String subtitle;
  final String type;
  final String? route;
  final dynamic arguments;
  final String? action;
  final List<Map<String, String>>? options;
  final bool? isCheck;

  const MenuItemConfig({
    this.icon,
    this.iconPath,
    required this.title,
    this.subtitle = '',
    required this.type,
    this.route,
    this.arguments,
    this.action,
    this.options,
    this.isCheck,
  });
}
