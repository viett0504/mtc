import 'package:flutter/material.dart';

class StatusBottomSheet extends StatelessWidget {
  final Function(String) onStatusSelected;

  const StatusBottomSheet({super.key, required this.onStatusSelected});

  static const TextStyle _itemStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  Widget _buildDivider() => const Divider(
        height: 0.1,
        color: Colors.grey,
        indent: 8,
        endIndent: 8,
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Trạng thái',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Tất cả', style: _itemStyle),
            onTap: () {
              onStatusSelected('Tất cả');
              Navigator.pop(context);
            },
          ),
          _buildDivider(),
          ListTile(
            title: const Text('Mới', style: _itemStyle),
            onTap: () {
              onStatusSelected('Mới');
              Navigator.pop(context);
            },
          ),
          _buildDivider(),
          ListTile(
            title: const Text('Đang thực hiện', style: _itemStyle),
            onTap: () {
              onStatusSelected('Đang thực hiện');
              Navigator.pop(context);
            },
          ),
          _buildDivider(),
          ListTile(
            title: const Text('Hoàn thành', style: _itemStyle),
            onTap: () {
              onStatusSelected('Hoàn thành');
              Navigator.pop(context);
            },
          ),
          _buildDivider(),
          ListTile(
            title: const Text('Tạm dừng', style: _itemStyle),
            onTap: () {
              onStatusSelected('Tạm dừng');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
