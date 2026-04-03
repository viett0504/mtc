import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/presentation/culture/controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ListInfoPage extends StatefulWidget {
  const ListInfoPage({super.key});

  @override
  State<ListInfoPage> createState() => _ListInfoPageState();
}

class _ListInfoPageState extends State<ListInfoPage> {
  late final CultureController _controller;

  late final String _categorySlug;
  late final int _page;
  late final int _perPage;
  late final String _categoryName; // nếu bạn muốn hiện tên trên appbar

  @override
  void initState() {
    super.initState();

    final args = Get.arguments as Map<String, dynamic>;
    _categorySlug = args['category_slug'] as String;
    _page = args['page'] as int? ?? 1;
    _perPage = args['perPage'] as int? ?? 10;
    _categoryName = args['name'] as String? ?? 'Danh sách';

    if (Get.isRegistered<CultureController>()) {
      _controller = CultureController.call;
    } else {
      _controller = Get.put(CultureController());
    }

    _controller.currentCategorySlug = _categorySlug;
    _controller.refreshBlogContent(categorySlug: _categorySlug);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(_categoryName),
      body: SmartRefresher(
        controller: _controller.refreshController,
        header: const WaterDropHeader(),
        footer: const ClassicFooter(),
        enablePullUp: true,
        enablePullDown: true,
        onRefresh: () => _controller.refreshBlogContent(
          categorySlug: _categorySlug,
        ),
        onLoading: _controller.loadMoreBlogContent,
        child: Obx(() {
          if (_controller.isLoading.value && _controller.listContent.isEmpty) {
            return const SizedBox();
          }

          // 2) Không loading & rỗng => empty-state
          if (_controller.listContent.isEmpty) {
            return const Center(
              child: Text("Hiện chưa có bài viết nào", style: TextStyles.heading2),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: _controller.listContent.length,
            itemBuilder: (_, index) {
              final BlogFeedPost item = _controller.listContent[index];
              final unescape = HtmlUnescape();
              final title = unescape.convert(item.title ?? '');
              return InkWell(
                onTap: () {
                  Get.toNamed(
                    Routes.news,
                    arguments: item,
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          (item.featuredImage?.origin ?? ''),
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const SizedBox(
                              height: 100,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 100,
                              color: Colors.grey,
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          title ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
