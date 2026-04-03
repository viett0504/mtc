import 'package:base_getx/presentation/asset_management/config/asset_menu_config.dart';
import 'package:base_getx/presentation/asset_management/widgets/asset_menu_tile.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';

class AssetPage extends StatelessWidget {
  const AssetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: const CustomAppBar('Tài sản'),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: AssetMenuConfig.menus.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => AssetMenuTile(
          config: AssetMenuConfig.menus[index],
        ),
      ),
    );
  }
}
