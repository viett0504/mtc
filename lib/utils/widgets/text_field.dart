import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class InputTextField extends StatelessWidget {
  final TextEditingController? controller;
  final TextStyle? textStyle;
  final TextInputType? inputType;
  final InputDecoration? decoration;
  final String? hintText;
  final TextStyle? hintStyle;
  final String? Function(String?)? validator;
  final BorderRadius? borderRadius;
  final BorderSide? borderSide;
  final bool? enable;
  final EdgeInsetsGeometry? padding;
  final Function()? onTap;
  final bool? readOnly;
  final bool? canRequestFocus;
  final int? maxLine;
  final int? minLine;
  final int? maxLength;
  final bool? filled;
  final Color? filledColor;
  final Widget? prefix;
  final Widget? prefixIcon;
  final Widget? suffix;
  final Widget? suffixIcon;
  final bool? obscureText;
  final String? errorText;
  final bool? isDense;
  final Function(String)? onChange;
  final Function(String)? onFieldSubmitted;
  final bool? autofocus;
  final FocusNode? focusNode;

  const InputTextField({
    super.key,
    this.controller,
    this.textStyle,
    this.inputType,
    this.decoration,
    this.hintText,
    this.hintStyle,
    this.validator,
    this.borderRadius,
    this.borderSide,
    this.enable,
    this.padding,
    this.onTap,
    this.readOnly,
    this.canRequestFocus,
    this.maxLine,
    this.minLine,
    this.maxLength,
    this.onChange,
    this.onFieldSubmitted,
    this.filled,
    this.filledColor,
    this.prefix,
    this.prefixIcon,
    this.suffix,
    this.suffixIcon,
    this.obscureText,
    this.errorText,
    this.isDense,
    this.autofocus,
    this.focusNode,
    void Function(String p1)? onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType ?? TextInputType.text,
      style: textStyle ?? TextStyles.caption,
      enabled: enable,
      onTap: onTap,
      maxLines: maxLine,
      minLines: minLine,
      maxLength: maxLength,
      textAlignVertical: TextAlignVertical.center,
      canRequestFocus: canRequestFocus ?? true,
      readOnly: readOnly ?? false,
      autofocus: autofocus ?? false,
      focusNode: focusNode,
      decoration: decoration ??
          InputDecoration(
            border: OutlineInputBorder(
              borderSide:
                  borderSide ?? const BorderSide(color: AppColors.border),
              borderRadius: borderRadius ?? BorderRadius.circular(16),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide:
                  borderSide ?? const BorderSide(color: AppColors.border),
              borderRadius: borderRadius ?? BorderRadius.circular(14),
            ),
            hintText: hintText,
            isDense: isDense ?? true,
            hintStyle: hintStyle ??
                TextStyles.caption.copyWith(color: Colors.grey),
            contentPadding: padding ??
                const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            fillColor: filledColor,
            filled: filled,
            prefixIcon: prefixIcon,
            prefix: prefix,
            suffix: suffix,
            suffixIcon: suffixIcon,
            errorText: errorText,
            counterText: '',
          ),
      validator: validator,
      onChanged: onChange,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText ?? false,
    );
  }
}
