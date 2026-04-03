import 'package:base_getx/presentation/change_password/change_password_controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:face_checkin_library/config/style/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  late final ChangePasswordController _controller;

  @override
  void initState() {
    _controller = ChangePasswordController();
    if (Get.isRegistered<ChangePasswordController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xF5F7FAFF),
      appBar: const CustomAppBar('Đổi mật khẩu'),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            Obx(
              () => PasswordField(
                label: 'Mật khẩu hiện tại',
                hintText: 'Nhập mật khẩu hiện tại',
                controller: _controller.currentPasswordController,
                errorText: _controller.currentPasswordError.value,
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => PasswordField(
                label: 'Mật khẩu mới',
                hintText: 'Nhập mật khẩu mới',
                controller: _controller.newPasswordController,
                errorText: _controller.newPasswordError.value,
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => PasswordField(
                label: 'Xác nhận mật khẩu',
                hintText: 'Nhập lại mật khẩu',
                controller: _controller.confirmPasswordController,
                errorText: _controller.confirmPasswordError.value,
              ),
            ),
            const Spacer(),
            Center(
              child: Row(
                children: [
                  Obx(
                    () => Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _controller.enableButton.value ? AppColors.primary : Colors.grey.shade300,
                          foregroundColor: _controller.enableButton.value ? Colors.white : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: _controller.enableButton.value ? 2 : 0,
                        ),
                        onPressed: _controller.enableButton.value
                            ? () async {
                                // Ẩn keyboard trước khi submit
                                FocusScope.of(context).unfocus();
                                // Gọi changePassword
                                await _controller.changePassword(context);
                              }
                            : null,
                        child: const Text(
                          'Xác nhận',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  final String label;
  final String? hintText;
  final String? errorText;
  final TextEditingController controller;

  const PasswordField({
    super.key,
    required this.label,
    this.hintText,
    required this.controller,
    this.errorText,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          obscureText: _obscureText,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'\\s')),
          ],
          onChanged: (value) {
            if (value.contains(' ')) {
              widget.controller.text = value.replaceAll(' ', '');
              widget.controller.selection = TextSelection.fromPosition(
                TextPosition(offset: widget.controller.text.length),
              );
            }
          },
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            hintText: widget.hintText,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: widget.errorText != null ? const BorderSide(color: Colors.red) : BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: widget.errorText != null
                  ? const BorderSide(color: Colors.red)
                  : const BorderSide(color: Colors.black12),
            ),
            errorText: widget.errorText,
            suffixIcon: IconButton(
              icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscureText = !_obscureText),
            ),
          ),
        ),
      ],
    );
  }
}
