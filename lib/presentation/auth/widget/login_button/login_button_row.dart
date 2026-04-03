import 'package:base_getx/core/sources/services/biometric/biometric_status.dart';
import 'package:base_getx/presentation/auth/widget/login_button/biometric_button.dart';
import 'package:base_getx/presentation/auth/widget/login_button/main_login_button.dart';
import 'package:flutter/material.dart';

class LoginButtonRow extends StatelessWidget {
  final bool isButtonActive;
  final VoidCallback onLoginPressed;
  final bool isLoadingBiometric;
  final BiometricStatus? biometricStatus;
  final VoidCallback onBiometricPressed;

  const LoginButtonRow({
    super.key,
    required this.isButtonActive,
    required this.onLoginPressed,
    required this.isLoadingBiometric,
    required this.biometricStatus,
    required this.onBiometricPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool showBiometric = !isLoadingBiometric &&
        biometricStatus != null &&
        biometricStatus!.isHardwareAvailable &&
        biometricStatus!.isEnrolledInSettings &&
        biometricStatus!.canAuthenticate;

    print("showBiometric: $showBiometric");

    return Row(
      children: [
        Expanded(child: MainLoginButton(isActive: isButtonActive, onPressed: onLoginPressed)),
        // if (showBiometric) ...[
        //   const SizedBox(width: 12),
        //   BiometricButton(status: biometricStatus!, onPressed: onBiometricPressed),
        // ],
      ],
    );
  }
}
