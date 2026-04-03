import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';

class CarouselItemWidget extends StatelessWidget {
  final BlogFeedPost item;

  const CarouselItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => Get.toNamed(Routes.news, arguments: item),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'carousel_news_${item.id ?? item.hashCode}',
                child: CachedNetworkImage(
                  imageUrl: item.featuredImage?.origin ?? '',
                  fit: BoxFit.cover,
                  memCacheWidth: 1000,
                  maxWidthDiskCache: 1000,
                  fadeInDuration: const Duration(milliseconds: 300),
                  fadeOutDuration: const Duration(milliseconds: 100),
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: Center(
                      child: Icon(
                        Icons.error_outline, // Icon lỗi rõ ràng
                        color: Colors.red.shade400,
                        size: 32,
                      ),
                    ),
                  ),
                  errorWidget: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.grey,
                            size: 40,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Không thể tải ảnh',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
