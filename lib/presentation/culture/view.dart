import 'package:base_getx/common/widget/error_popup.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/culture/controller.dart';
import 'package:base_getx/presentation/news_detail/view.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CulturePage extends StatefulWidget {
  const CulturePage({super.key});

  @override
  State<CulturePage> createState() => _CulturePageState();
}

class _CulturePageState extends State<CulturePage> {
  late final CultureController _controller;

  @override
  void initState() {
    _controller = CultureController();
    if (Get.isRegistered<CultureController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getListBlog();
    super.initState();
  }

  Widget _buildItem(dynamic list, Function() onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Container(
          decoration: BoxDecoration(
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
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        list.name ?? '',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C2C2C),
                          letterSpacing: -0.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar('Văn hoá Thịnh Cường'),
      body: Obx(
        () {
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: _controller.listCulture.length,
            itemBuilder: (BuildContext context, int index) {
              final list = _controller.listCulture[index];
              return _buildItem(list, () async {
                if (list.count == 1) {
                  final result = await _controller.checkCountListBlog(
                    list.slug!,
                    page: 1,
                    pageSize: 1,
                  );
                  if (result != null) {
                    Get.to(() => NewsPage(news: result.first));
                  } else {
                    Get.toNamed(
                      Routes.listInfo,
                      arguments: {
                        'category_slug': list.slug,
                        'page': _controller.currentPage,
                        'per_page': _controller.pageSize,
                        'name': list.name,
                      },
                    );
                  }
                } else {
                  Get.toNamed(
                    Routes.listInfo,
                    arguments: {
                      'category_slug': list.slug,
                      'page': _controller.currentPage,
                      'per_page': _controller.pageSize,
                      'name': list.name,
                    },
                  );
                }
              });
            },
          );
        },
      ),
    );
  }
}
