import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/auth/controller.dart';
import 'package:base_getx/presentation/auth/widget/header_section.dart';
import 'package:base_getx/presentation/auth/widget/login_button/login_button_row.dart';
import 'package:base_getx/presentation/auth/widget/password_field.dart';
import 'package:base_getx/presentation/auth/widget/username_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginForm extends StatefulWidget {
  final LoginController controller;
  const LoginForm({super.key, required this.controller});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final FocusNode _focusNodePassword = FocusNode();

  bool _isButtonActive = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    widget.controller.controllerUsername.addListener(_updateButtonState);
    widget.controller.controllerPassword.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    widget.controller.controllerUsername.removeListener(_updateButtonState);
    widget.controller.controllerPassword.removeListener(_updateButtonState);
    _focusNodePassword.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    final isActive = widget.controller.controllerUsername.text.trim().isNotEmpty &&
        widget.controller.controllerPassword.text.trim().isNotEmpty;

    if (_isButtonActive != isActive) {
      setState(() => _isButtonActive = isActive);
    }
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      final success = await widget.controller.login();
      if (success && mounted) {
        Get.offAllNamed(Routes.main);
      }
    }
  }

  Future<void> _handleQuickLogin() async {
    FocusScope.of(context).unfocus();
    final success = await widget.controller.quickLogin();
    if (success && mounted) {
      Get.offAllNamed(Routes.main);
    }
  }

  void _handleSwitchAccount() {
    widget.controller.switchToOtherAccount();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _containerDecoration(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 32),
      margin: const EdgeInsets.only(top: 16),
      child: Form(
        key: _formKey,
        child: Obx(() {
          final hasRemembered = widget.controller.hasRememberedAccount.value;
          final showPasswordInput = widget.controller.showPasswordInput.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HeaderSection(),
              const SizedBox(height: 32),
              UsernameField(
                readOnly: hasRemembered,
                controller: widget.controller.controllerUsername,
              ),
              const SizedBox(height: 20),
              if (!hasRemembered || showPasswordInput) ...[
                const SizedBox(height: 16),
                PasswordField(
                  controller: widget.controller.controllerPassword,
                  focusNode: _focusNodePassword,
                  obscureText: _obscurePassword,
                  onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!hasRemembered)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(
                            () => Checkbox(
                              value: widget.controller.rememberMe.value,
                              onChanged: (value) {
                                widget.controller.rememberMe.value = value ?? false;
                              },
                              activeColor: AppColors.primary,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              widget.controller.rememberMe.value = !widget.controller.rememberMe.value;
                            },
                            child: const Text(
                              "Ghi nhớ đăng nhập",
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    if (hasRemembered && showPasswordInput) const SizedBox.shrink(),
                    GestureDetector(
                      onTap: () => Get.toNamed(Routes.forgotPassword),
                      child: const Text(
                        "Quên mật khẩu?",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasRemembered && showPasswordInput) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: _handleSwitchAccount,
                      child: const Text(
                        "Đăng nhập với tài khoản khác?",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
              if (hasRemembered && !showPasswordInput)
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _handleSwitchAccount,
                    child: const Text(
                      "Đăng nhập với tài khoản khác?",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 28),
              Obx(() {
                final hasRemembered = widget.controller.hasRememberedAccount.value;
                final showPasswordInput = widget.controller.showPasswordInput.value;
                final shouldUseQuickLogin = hasRemembered && !showPasswordInput;

                return LoginButtonRow(
                  isButtonActive: shouldUseQuickLogin ? true : _isButtonActive,
                  onLoginPressed: shouldUseQuickLogin ? _handleQuickLogin : _handleLogin,
                  isLoadingBiometric: widget.controller.isLoadingBiometric.value,
                  biometricStatus: widget.controller.biometricStatus.value,
                  onBiometricPressed: widget.controller.handleBiometricLogin,
                );
              }),
            ],
          );
        }),
      ),
    );
  }

  BoxDecoration _containerDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(32),
        topRight: Radius.circular(32),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 15,
          offset: const Offset(0, -3),
        ),
      ],
    );
  }
}
