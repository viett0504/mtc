import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:flutter/material.dart';

class StatusDropdown extends StatelessWidget {
  final String? selectedStatus;
  final List<StatusModel> statuses;
  final ValueChanged<StatusModel?> onChanged;

  const StatusDropdown({
    super.key,
    required this.selectedStatus,
    required this.statuses,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text(
              'Trạng thái',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(
              width: 5,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<StatusModel>(
              value: statuses.isNotEmpty
                  ? statuses.firstWhere(
                      (e) => e.name == selectedStatus,
                      orElse: () => statuses.first,
                    )
                  : null,
              isExpanded: true,
              items: statuses
                  .map((status) => DropdownMenuItem<StatusModel>(
                        value: status,
                        child: Text(status.name ?? ''),
                      ))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
