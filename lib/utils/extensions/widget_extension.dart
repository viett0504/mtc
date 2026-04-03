import 'dart:ui';

import 'package:base_getx/core/models/leave/leave.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

extension LoadingExt on EasyLoading {
  Future<void> loading({bool dismissOnTap = false}) {
    return EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: dismissOnTap,
    );
  }
}

Color getStatusColor(LeaveState state) {
  return switch (state) {
    LeaveState.validate => const Color(0xFFB0E799),
    LeaveState.refuse => const Color(0xFFFEECEB),
    _ => const Color(0xFFFFE599),
  };
}

Color getStatusTextColor(LeaveState state) {
  return switch (state) {
    LeaveState.validate => const Color(0xFF38761D),
    LeaveState.refuse => const Color(0xFFF04438),
    _ => const Color(0xFFDEA500),
  };
}
