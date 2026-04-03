import 'package:base_getx/utils/widgets/get_status_assets.dart';
import 'package:flutter/material.dart';

class AssetStatusChip extends StatelessWidget {
  final String? status;

  const AssetStatusChip({
    super.key,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: getStatusColor(status),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        getStatusText(status ?? '---'),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}
