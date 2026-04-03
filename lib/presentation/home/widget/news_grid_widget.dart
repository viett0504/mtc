import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/presentation/home/widget/news_tab_switcher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:html_unescape/html_unescape.dart';

class NewsGridWidget extends StatelessWidget {
  final HomeController controller;
  final ScrollController? scrollController;

  const NewsGridWidget({
    super.key,
    required this.controller,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    return Obx(() {
      final isNhanSuTab = controller.indexTab == 0;
      // Chọn danh sách tin tức dựa trên tab đang chọn
      final listNews = isNhanSuTab ? controller.listNewsNS : controller.listNewsMKT;

      if (listNews.isEmpty) {
        // Hiển thị giao diện "Không có dữ liệu" khi danh sách rỗng
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: NewsTabSwitcher(
                controller: controller,
                scrollController: scrollController,
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon tìm kiếm
                    Icon(
                      Icons.search,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Không có dữ liệu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Chưa có tin tức nào',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }

      // Hiển thị danh sách tin tức dạng lưới
      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: NewsTabSwitcher(
              controller: controller,
              scrollController: scrollController,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                childCount: listNews.length,
                addAutomaticKeepAlives: true,
                addRepaintBoundaries: true,
                (_, index) {
                  final item = listNews[index];
                  return _NewsCard(
                    item: item,
                    isTablet: isTablet,
                  );
                },
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                // 3 cột cho Tablet, 2 cột cho điện thoại
                crossAxisCount: isTablet ? 3 : 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                // Tỷ lệ khung hình (chiều rộng/chiều cao)
                childAspectRatio: isTablet ? 1.35 : 1.25,
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _NewsCard extends StatelessWidget {
  final BlogFeedPost item;
  final bool isTablet;

  const _NewsCard({
    required this.item,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final unescape = HtmlUnescape();
    final title = unescape.convert(item.title ?? '');

    return RepaintBoundary(
      child: InkWell(
        onTap: () => Get.toNamed(Routes.news, arguments: item),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'news_${item.id ?? item.hashCode}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl: item.featuredImage?.origin ?? '',
                  height: isTablet ? 120 : 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: isTablet ? 120 : 100,
                    color: Colors.grey.shade200,
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: isTablet ? 120 : 100,
                    color: Colors.grey.shade300,
                    child: Center(
                      child: Icon(Icons.error_outline, color: Colors.red.shade400, size: 32),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                title, // ✅ Đã decode
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bodyText.copyWith(
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  fontSize: isTablet ? 14 : 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
