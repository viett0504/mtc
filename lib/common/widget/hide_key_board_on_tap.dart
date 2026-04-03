import 'package:flutter/material.dart';

Widget HideKeyboardWidget({required Widget child}) {
  return GestureDetector(
    behavior: HitTestBehavior.translucent,
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: child,
  );
}
