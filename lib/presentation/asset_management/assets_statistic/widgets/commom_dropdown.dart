import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/asset_report/regular_maintenance_report/regular_maintenance_model.dart';
import 'package:flutter/material.dart';

class DropDownItem {
  final int? id;
  final String name;

  DropDownItem({required this.name, this.id});
}

class CommonDropDown extends StatefulWidget {
  final List<DropDownItem> items;
  final Function(int?)? onChanged;
  final String label;
  final bool includeAllOption;

  const CommonDropDown({
    super.key,
    required this.items,
    this.onChanged,
    this.label = 'Chọn',
    this.includeAllOption = true,
  });

  @override
  State<CommonDropDown> createState() => _CommonDropDownState();
}

class _CommonDropDownState extends State<CommonDropDown> {
  String selectedText = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final List<DropDownItem> fullList = widget.includeAllOption
        ? [DropDownItem(id: null, name: 'Tất cả'), ...widget.items]
        : widget.items;

    final nameToIdMap = {
      for (final item in fullList) item.name: item.id,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: TextStyles.caption2),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: selectedText,
            selectedItemBuilder: (context) => fullList.map((item) {
              return DropdownMenuItem(
                value: item.name,
                child: Text(item.name, style: TextStyles.caption2),
              );
            }).toList(),
            items: fullList.map((item) {
              bool isSelected = item.name == selectedText;
              return DropdownMenuItem<String>(
                value: item.name,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFEE2E2) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.name,
                    style: TextStyles.caption2.copyWith(
                      color: isSelected ? const Color(0xFF8D2929) : const Color(0xFF0D1017),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => selectedText = value!);
              widget.onChanged?.call(nameToIdMap[selectedText]);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            icon: const Icon(Icons.arrow_drop_down),
          ),
        ),
      ],
    );
  }
}
