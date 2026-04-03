import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/home/controller.dart';

class NewsTabSwitcher extends StatelessWidget {
  final HomeController controller;
  final ScrollController? scrollController;

  const NewsTabSwitcher({
    super.key,
    required this.controller,
    this.scrollController,
  });

  void _onTabTap(int index) {
    controller.setTabAt(index);
    if (scrollController != null && scrollController!.hasClients) {
      scrollController!.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const tabNames = ['Bản tin nhân sự', 'Bản tin marketing'];
    return Obx(
      () {
        final currentTab = controller.indexTab;
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = (constraints.maxWidth - 8) / 2;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    left: currentTab * tabWidth + 4,
                    top: 4,
                    bottom: 4,
                    child: Container(
                      width: tabWidth - 4,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFAB5656).withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(2, (index) {
                      final isSelected = currentTab == index;
                      return Expanded(
                        child: InkWell(
                          onTap: () => _onTabTap(index),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            alignment: Alignment.center,
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              style: TextStyles.title.copyWith(
                                color: isSelected ? Colors.white : Colors.black54,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              ),
                              child: Text(
                                tabNames[index],
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
