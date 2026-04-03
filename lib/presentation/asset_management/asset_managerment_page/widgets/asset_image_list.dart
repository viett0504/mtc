import 'dart:convert';
import 'package:flutter/material.dart';

class AssetImageWidget extends StatelessWidget {
  final String? base64String;
  final int? cacheWidth;
  final int? cacheHeight;

  const AssetImageWidget({
    super.key,
    this.base64String,
    this.cacheWidth = 400,
    this.cacheHeight = 250, // Giảm từ 300 xuống 250
  });

  @override
  Widget build(BuildContext context) {
    if (base64String == null || base64String!.isEmpty) {
      return _buildPlaceholder();
    }

    try {
      final bytes = base64Decode(base64String!);

      return Image.memory(
        bytes,
        width: double.infinity,
        height: 180, // Giảm từ 200 xuống 180
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return frame != null ? child : _buildPlaceholder();
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint("Error loading image: $error");
          return _buildPlaceholder();
        },
      );
    } catch (e) {
      debugPrint("Error decoding base64: $e");
      return _buildPlaceholder();
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      height: 180, // Giảm từ 200 xuống 180
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
      ),
    );
  }
}
