import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/culture_content/culture_model.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class CultureController extends GetxController {
  static CultureController get call => Get.find<CultureController>();

  BlogRepository get _blogRepository => BlogRepository.call;
  final _listCulture = <Category>[].obs;

  List<Category> get listCulture => _listCulture;

  final _listContent = <BlogFeedPost>[].obs;

  List<BlogFeedPost> get listContent => _listContent;

  final _refreshController = RefreshController();
  RefreshController get refreshController => _refreshController;

  final RxBool isLoading = false.obs;
  int currentPage = 1;
  final int pageSize = 10;
  bool isLastPage = false;
  String? currentCategorySlug;


  Future<void> getListBlog() async {
    try {
      if (EasyLoading.instance.w != null) {
        EasyLoading.show(
          maskType: EasyLoadingMaskType.black,
          dismissOnTap: false,
        );
      }
      final result = await _blogRepository.getListBlog();
      _listCulture.assignAll(result.categories ?? []);
    } catch (e) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError('Không thể tải danh mục.');
      }
    }
  }
  Future<List<BlogFeedPost>?> checkCountListBlog(
      String slug, {
        int page = 1,
        int pageSize = 10,
      }) async {
    try {
      final data = await _blogRepository.getListBannerWp(
        categorySlug: slug,
        page: page,
        perPage: pageSize,
      );
      return data.posts;
    } catch (e) {
      return [];
    }
  }

  Future<void> refreshBlogContent({required String categorySlug}) async {
    currentCategorySlug = categorySlug;
    currentPage = 1;
    isLastPage = false;

    isLoading.value = true;
    _listContent.clear();
    if (EasyLoading.instance.w != null) {
      EasyLoading.show(
        maskType: EasyLoadingMaskType.black,
        dismissOnTap: false,
      );
    }
    await getBlogContent(page: currentPage, isRefresh: true);
  }


  Future<void> loadMoreBlogContent() async {
    if (isLastPage || currentCategorySlug == null) {
      _refreshController.loadNoData();
      return;
    }
    currentPage += 1;
    await getBlogContent(page: currentPage, isRefresh: false);
  }


  Future<void> getBlogContent({
    required int page,
    required bool isRefresh,
  }) async {
    try {
      if (isRefresh) {
        isLoading.value = true;
      }

      final BlogFeedResponse result = await _blogRepository.getListBannerWp(
        categorySlug: currentCategorySlug!,
        page: page,
        perPage: pageSize,
      );

      final posts = result.posts ?? [];

      if (isRefresh) {
        _listContent.assignAll(posts);
        _refreshController.refreshCompleted();
      } else {
        _listContent.addAll(posts);
        _refreshController.loadComplete();
      }

      final totalPages = result.totalPages ?? 1;
      isLastPage = page >= totalPages || posts.length < pageSize;
      if (isLastPage) {
        _refreshController.loadNoData();
      }
    } catch (e) {
      if (isRefresh) {
        _refreshController.refreshFailed();
        if (EasyLoading.instance.w != null) {
          EasyLoading.showError('Không thể tải bài viết.');
        }
      } else {
        _refreshController.loadFailed();
      }
    } finally {
      if (isRefresh) {
        isLoading.value = false;
        if (EasyLoading.instance.w != null) {
          EasyLoading.dismiss();
        }
      }
    }
  }
  void clearData() {
    _listContent.clear();
    _listCulture.clear();
    currentCategorySlug = null;
    currentPage = 1;
    isLastPage = false;
    isLoading.value = false;

    // reset lại refresh controller để tránh lỗi “load no data”
    try {
      _refreshController.resetNoData();
    } catch (_) {}
  }
  @override
  void onClose() {
    _refreshController.dispose();
    super.onClose();
  }
}
