import 'package:base_getx/presentation/asset_management/config/asset_menu_config.dart';
import 'package:base_getx/presentation/asset_management/widgets/maintenance_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class AssetMenuTile extends StatelessWidget {
  final AssetMenuItem config;

  const AssetMenuTile({
    super.key,
    required this.config,
  });

  static const _iconSize = 18.0;
  static const _spacing = 14.0;
  static const _primaryIconColor = Color(0xFFA13636);

  void _handleTap(BuildContext context) {
    if (config.showBottomSheet) {
      MaintenanceBottomSheet.show(context);
    } else {
      _navigateTo(config.route);
    }
  }

  void _navigateTo(String route) {
    Get.toNamed(route)?.catchError((e) {
      debugPrint('Navigation error to $route: $e');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _handleTap(context),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: _buildDecoration(),
          child: Row(
            children: [
              _buildIcon(),
              const SizedBox(width: _spacing),
              _buildTitle(),
              const SizedBox(width: 8),
              _buildArrow(),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: const Color(0xFFF0F0F0),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: _primaryIconColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: SvgPicture.asset(
          config.iconPath,
          width: _iconSize,
          height: _iconSize,
          colorFilter: const ColorFilter.mode(
            _primaryIconColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Expanded(
      child: Text(
        config.title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2C2C2C),
          letterSpacing: -0.2,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildArrow() {
    return Icon(
      Icons.chevron_right_rounded,
      size: 20,
      color: Colors.grey[400],
    );
  }
}
