// Model cho bottom sheet item
import 'package:flutter/material.dart';

class BottomSheetItemData {
  final String title;
  final VoidCallback onTap;

  const BottomSheetItemData({
    required this.title,
    required this.onTap,
  });
}
