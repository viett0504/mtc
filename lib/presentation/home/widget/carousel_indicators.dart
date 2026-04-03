// ignore_for_file: public_member_api_docs, sort_constructors_first
// base_getx/presentation/home/widgets/carousel_indicators.dart
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/home/controller.dart';

class CarouselIndicators extends StatelessWidget {
  final List<dynamic> listImg;
  final int activeIndex;
  final HomeController controller;

  const CarouselIndicators({
    super.key,
    required this.listImg,
    required this.activeIndex,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: listImg.mapIndexed((index, entry) {
        final isActive = activeIndex == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
          width: isActive ? 18 : 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: isActive ? AppColors.primary : AppColors.primary.withOpacity(0.3),
          ),
          child: InkWell(
            onTap: () => controller.sliderController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.ease,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }).toList(),
    );
  }
}
