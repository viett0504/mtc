import 'dart:convert';

import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:flutter/material.dart';

class AssetImages extends StatelessWidget {
  final String? avatarBase64;

  const AssetImages({
    super.key,
    this.avatarBase64,
  });

  @override
  Widget build(BuildContext context) {
    const double height = 160.0;

    if (avatarBase64 != null && avatarBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(avatarBase64!);
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          child: Image.memory(
            bytes,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _fallbackImage(height),
          ),
        );
      } catch (e) {
        return _fallbackImage(height);
      }
    }

    return _fallbackImage(height);
  }

  Widget _fallbackImage(double height) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(12),
        topRight: Radius.circular(12),
      ),
      child: Image.asset(
        Assets.images.imgAsset.path,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: height,
          color: Colors.grey.shade200,
          child: const Icon(
            Icons.broken_image,
            size: 60,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}
