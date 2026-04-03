// organization_app_bar.dart

import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';

class OrganizationAppBar extends StatelessWidget implements PreferredSizeWidget {
  const OrganizationAppBar({
    super.key,
    required this.canGoBack,
    required this.onBack,
    this.titleAppBar = "Sơ đồ tổ chức",
  });

  /// Xác định xem có thể quay lại trong lịch sử điều hướng không
  final bool canGoBack;

  /// Callback khi nhấn nút quay lại
  final VoidCallback onBack;

  final String? titleAppBar;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.defaultGradient,
          ),
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(8),
            bottomLeft: Radius.circular(8),
          ),
        ),
      ),
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(8),
          bottomLeft: Radius.circular(8),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_sharp, color: Colors.white),
        onPressed: () {
          if (canGoBack) {
            onBack();
          } else {
            Navigator.of(context).pop();
          }
        },
      ),
      title: Text(
        titleAppBar!,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
