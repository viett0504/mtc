import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:flutter/material.dart';

class StatusSelectorContent extends StatefulWidget {
  final List<StatusModel> statuses;
  final StatusModel? selected;
  final ValueChanged<StatusModel> onConfirm;

  const StatusSelectorContent({
    required this.statuses,
    required this.selected,
    required this.onConfirm,
  });

  @override
  State<StatusSelectorContent> createState() => _StatusSelectorContentState();
}

class _StatusSelectorContentState extends State<StatusSelectorContent> {
  late StatusModel? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              const SizedBox(width: 16),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Chọn trạng thái',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 1),

          // List radio buttons
          ...widget.statuses.map((status) {
            return RadioListTile<StatusModel>(
              title: Text(status.name ?? ''),
              value: status,
              groupValue: _selectedStatus,
              onChanged: (val) {
                setState(() => _selectedStatus = val);
              },
            );
          }).toList(),

          const SizedBox(height: 8),

          // Confirm button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Xác nhận'),
                onPressed: () {
                  if (_selectedStatus != null) {
                    widget.onConfirm(_selectedStatus!);
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}
