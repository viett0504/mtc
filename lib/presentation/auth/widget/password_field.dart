import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/auth/decoration.dart';
import 'package:flutter/material.dart';

class PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool obscureText;
  final VoidCallback onToggleObscure;

  const PasswordField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.obscureText,
    required this.onToggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      style: TextStyles.bodyText,
      keyboardType: TextInputType.visiblePassword,
      decoration: inputDecoration('Mật khẩu', 'Nhập mật khẩu', Icons.lock_outline_rounded).copyWith(
        suffixIcon: IconButton(
          onPressed: onToggleObscure,
          icon: Icon(obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.grey[600]),
        ),
      ),
      validator: (value) => (value == null || value.isEmpty) ? "Mật khẩu không được để trống." : null,
    );
  }
}
