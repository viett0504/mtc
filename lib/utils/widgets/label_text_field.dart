import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/utils/widgets/text_field.dart';

class LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final bool isRequired;
  final TextStyle? labelStyle;
  final TextStyle? requiredStyle;
  final String? icon;
  final bool? enabled;
  final void Function(String)? onChanged;
  final Widget? child;

  const LabeledTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.isRequired = true,
    this.labelStyle,
    this.requiredStyle,
    this.icon,
    this.enabled,
    this.onChanged,
    this.child,
  });

  // Mapping of string names to IconData
  static const Map<String, IconData> _iconMap = {
    'search': Icons.search,
    'edit': Icons.edit,
    'visibility': Icons.visibility,
    'date': Icons.date_range_sharp,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: labelStyle ??
                  TextStyles.caption.copyWith(
                    fontSize: 14,
                    color: Colors.black,
                  ),
            ),
            const SizedBox(width: 5),
            if (isRequired)
              Text(
                '*',
                style: requiredStyle ??
                    const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.red,
                    ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        child ??
            InputTextField(
              controller: controller,
              filledColor: Colors.white,
              filled: true,
              hintText: hintText,
              suffixIcon: icon != null ? Icon(_iconMap[icon]) : null,
              maxLength: 100,
              enable: enabled,
              onChanged: onChanged,
            ),
      ],
    );
  }
}
