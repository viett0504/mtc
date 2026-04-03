import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:base_getx/presentation/home/widget/carousel_indicators.dart';
import 'package:base_getx/presentation/home/widget/carousel_item_widget.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CarouselBanner extends StatelessWidget {
  final HomeController controller;

  const CarouselBanner({super.key, required this.controller});

  static const double bannerHeight = 200.0;
  static const double carouselHeight = 180.0;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          const SizedBox(height: 6),
          SizedBox(
            height: bannerHeight,
            child: controller.listNewsNS.isEmpty ? _buildLoadingPlaceholder() : _buildCarousel(),
          ),
          const SizedBox(height: 10),
          if (controller.listNewsNS.isNotEmpty)
            CarouselIndicators(
              listImg: controller.listNewsNS.take(6).toList(),
              activeIndex: controller.indexCarousel,
              controller: controller,
            ),
        ],
      ),
    );
  }

  Widget _buildCarousel() {
    // Lấy tối đa 6 phần tử đầu
    final displayList = controller.listNewsNS.take(6).toList();

    return CarouselSlider.builder(
      itemCount: displayList.length,
      itemBuilder: (context, index, realIndex) {
        BlogFeedPost item = displayList[index];
        return CarouselItemWidget(item: item);
      },
      carouselController: controller.sliderController,
      options: CarouselOptions(
        height: carouselHeight,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 4),
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        autoPlayCurve: Curves.fastOutSlowIn,
        enlargeCenterPage: true,
        enlargeFactor: 0.25,
        enableInfiniteScroll: displayList.length > 1,
        viewportFraction: 0.85,
        onPageChanged: (index, reason) => controller.setCarouselAt(index),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}
