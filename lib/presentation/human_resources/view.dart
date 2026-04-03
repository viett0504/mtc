// human_resources_page.dart
import 'package:base_getx/presentation/human_resources/human_resource_controller.dart';
import 'package:base_getx/presentation/human_resources/widgets/human_resource_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';

class HumanResourcesPage extends StatelessWidget {
  const HumanResourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Khởi tạo controller (có thể move vào binding nếu muốn)
    final controller = Get.put(HumanResourceController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar('Nhân sự'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 4, bottom: 28),
        child: Column(
          children: controller.menuSections.map((section) {
            // Lọc các item được phép hiển thị
            final visibleItems = section.items.where((item) => item.shouldShow?.call() ?? true).toList();

            if (visibleItems.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: section.title),
                ...visibleItems.asMap().entries.map((entry) {
                  return MenuCardItem(
                    item: entry.value,
                    isLast: entry.key == visibleItems.length - 1,
                  );
                }),
                const SizedBox(height: 8),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
