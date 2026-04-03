import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MantenanceDropdown extends StatelessWidget {
  final RxString selectedValue;          // '' = chưa chọn
  final List<String> items;
  final String hintText;

  /// Nếu muốn hiển thị label khác value (vd map code -> text)
  final String Function(String v)? labelBuilder;

  /// Optional: icon/leading bên trái (vd chấm màu)
  final Widget? Function(String v)? leadingBuilder;

  final ValueChanged<String?>? onChanged;
  final bool enabled;

  const MantenanceDropdown({
    super.key,
    required this.selectedValue,
    required this.items,
    required this.hintText,
    this.labelBuilder,
    this.leadingBuilder,
    this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = selectedValue.value.trim();
      final value = current.isEmpty ? null : current;

      return Container(
        decoration: BoxDecoration(
          color: enabled ? Colors.white : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xffebebeb)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            icon: const Padding(
              padding: EdgeInsets.only(right: 4),
              child: Icon(Icons.arrow_drop_down, color: Colors.grey),
            ),
            value: value,
            hint: Text(
              hintText,
              style: TextStyles.caption.copyWith(color: Colors.grey),
            ),
            items: items.map((v) {
              final leading = leadingBuilder?.call(v);
              return DropdownMenuItem<String>(
                value: v,
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading,
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        labelBuilder?.call(v) ?? v,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.caption.copyWith(color: Colors.black),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: enabled
                ? (newValue) {
              selectedValue.value = newValue ?? '';
              onChanged?.call(newValue);
            }
                : null,
            dropdownColor: Colors.white,
          ),
        ),
      );
    });
  }
}