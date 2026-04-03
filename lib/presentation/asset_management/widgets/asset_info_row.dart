import 'package:flutter/material.dart';

class AssetInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showMachineCode;
  final String machineCode;

  const AssetInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.showMachineCode = false,
    this.machineCode = 'Không có dữ liệu',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 13),
            children: [
              TextSpan(
                text: '$label: ',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              TextSpan(
                text: value,
                style: const TextStyle(color: Color(0xFF333333)),
              ),
            ],
          ),
        ),
        if (showMachineCode) ...[
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 12),
              children: [
                const TextSpan(
                  text: 'Mã máy: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                TextSpan(
                  text: machineCode,
                  style: const TextStyle(color: Color(0xFF333333)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
