import 'package:base_getx/core/models/work_management/detail_task_model.dart';
import 'package:flutter/material.dart';

class PriorityDropdown extends StatefulWidget {
  final MucDoModel? value;
  final List<MucDoModel>? options; // Chấp nhận nullable
  final ValueChanged<MucDoModel> onChanged;

  const PriorityDropdown({
    super.key,
    this.value,
    this.options,
    required this.onChanged,
  });

  @override
  State<PriorityDropdown> createState() => _PriorityDropdownState();
}

class _PriorityDropdownState extends State<PriorityDropdown> {
  MucDoModel? selected;

  /// Default values nếu không truyền
  final List<MucDoModel> defaultOptions = [
    MucDoModel(keyMucDo: 'low', valueMucDo: 'Thấp'),
    MucDoModel(keyMucDo: 'medium', valueMucDo: 'Trung bình'),
    MucDoModel(keyMucDo: 'height', valueMucDo: 'Cao'),
  ];

  List<MucDoModel> get mucDoOptions =>
      (widget.options == null || widget.options!.isEmpty)
          ? defaultOptions
          : widget.options!;

  @override
  void initState() {
    super.initState();
    selected = widget.value;
  }

  @override
  void didUpdateWidget(covariant PriorityDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      setState(() {
        selected = widget.value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            text: 'Mức độ ưu tiên ',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.black,
            ),
            children: [
              TextSpan(
                text: '*',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<MucDoModel>(
              isExpanded: true,
              hint: const Text(
                'Chọn mức độ',
                style: TextStyle(color: Colors.grey),
              ),
              value: selected,
              icon: const Icon(Icons.arrow_drop_down),
              items: mucDoOptions.map((MucDoModel value) {
                return DropdownMenuItem<MucDoModel>(
                  value: value,
                  child: Text(
                    value.valueMucDo ?? '',
                    style: const TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => selected = value);
                  widget.onChanged(value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
