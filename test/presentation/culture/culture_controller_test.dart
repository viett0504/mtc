import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/culture_content/culture_model.dart';
import 'package:base_getx/core/repository/blog_repo.dart';
import 'package:base_getx/presentation/culture/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ─── Fake BlogRepository ─────────────────────────────────────────────────────

class FakeBlogRepository extends Fake implements BlogRepository {
  // Configurable responses
  CultureModel? listBlogResult;
  BlogFeedResponse? listBannerResult;
  Exception? listBlogException;
  Exception? listBannerException;

  // Call tracking
  bool getListBlogCalled = false;
  bool getListBannerWpCalled = false;
  String? lastCategorySlug;
  int? lastPage;

  @override
  Future<CultureModel> getListBlog() async {
    getListBlogCalled = true;
    if (listBlogException != null) throw listBlogException!;
    return listBlogResult ??
        CultureModel(total: 0, categories: []);
  }

  @override
  Future<BlogFeedResponse> getListBannerWp({
    required String categorySlug,
    int page = 1,
    int perPage = 10,
  }) async {
    getListBannerWpCalled = true;
    lastCategorySlug = categorySlug;
    lastPage = page;
    if (listBannerException != null) throw listBannerException!;
    return listBannerResult ??
        BlogFeedResponse(posts: [], totalPages: 1);
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

CultureModel _cultureModel({int count = 2}) => CultureModel(
      total: count,
      categories: List.generate(
        count,
        (i) => Category(id: i + 1, slug: 'cat-${i + 1}', name: 'Danh mục ${i + 1}', count: 5),
      ),
    );

BlogFeedResponse _feedResponse({int postCount = 3, int totalPages = 1, int page = 1}) =>
    BlogFeedResponse(
      page: page,
      totalPages: totalPages,
      totalPosts: postCount,
      posts: List.generate(
        postCount,
        (i) => BlogFeedPost(id: i + 1, title: 'Bài viết ${i + 1}', url: 'https://example.com/${i + 1}'),
      ),
    );

// ─── Main ─────────────────────────────────────────────────────────────────────

void main() {
  late CultureController controller;
  late FakeBlogRepository fakeRepo;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeRepo = FakeBlogRepository();

    // BlogRepository.call uses Injection.locator (GetIt)
    if (Injection.locator.isRegistered<BlogRepository>()) {
      Injection.locator.unregister<BlogRepository>();
    }
    Injection.locator.registerSingleton<BlogRepository>(fakeRepo);

    controller = Get.put(CultureController());
  });

  tearDown(() {
    Get.reset();
    if (Injection.locator.isRegistered<BlogRepository>()) {
      Injection.locator.unregister<BlogRepository>();
    }
  });

  // ── Initialization ──────────────────────────────────────────────────────────
  group('CultureController - Initialization', () {
    test('listCulture is empty initially', () {
      expect(controller.listCulture, isEmpty);
    });

    test('listContent is empty initially', () {
      expect(controller.listContent, isEmpty);
    });

    test('isLoading is false initially', () {
      expect(controller.isLoading.value, isFalse);
    });

    test('currentPage starts at 1', () {
      expect(controller.currentPage, 1);
    });

    test('pageSize is 10', () {
      expect(controller.pageSize, 10);
    });

    test('isLastPage is false initially', () {
      expect(controller.isLastPage, isFalse);
    });

    test('currentCategorySlug is null initially', () {
      expect(controller.currentCategorySlug, isNull);
    });
  });

  // ── getListBlog ─────────────────────────────────────────────────────────────
  group('CultureController - getListBlog', () {
    test('success: populates listCulture with categories', () async {
      fakeRepo.listBlogResult = _cultureModel(count: 3);

      await controller.getListBlog();

      expect(controller.listCulture.length, 3);
      expect(controller.listCulture.first.name, 'Danh mục 1');
      expect(fakeRepo.getListBlogCalled, isTrue);
    });

    test('success: replaces previous listCulture', () async {
      fakeRepo.listBlogResult = _cultureModel(count: 3);
      await controller.getListBlog();

      fakeRepo.listBlogResult = _cultureModel(count: 1);
      await controller.getListBlog();

      expect(controller.listCulture.length, 1);
    });

    test('success: null categories defaults to empty list', () async {
      fakeRepo.listBlogResult = CultureModel(total: 0, categories: null);

      await controller.getListBlog();

      expect(controller.listCulture, isEmpty);
    });

    test('error: listCulture remains empty, does not crash', () async {
      fakeRepo.listBlogException = Exception('Network error');

      await expectLater(controller.getListBlog(), completes);

      expect(controller.listCulture, isEmpty);
    });
  });

  // ── checkCountListBlog ──────────────────────────────────────────────────────
  group('CultureController - checkCountListBlog', () {
    test('returns list of posts on success', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 5);

      final result = await controller.checkCountListBlog('cat-1');

      expect(result, isNotNull);
      expect(result!.length, 5);
      expect(fakeRepo.lastCategorySlug, 'cat-1');
    });

    test('returns empty list on error', () async {
      fakeRepo.listBannerException = Exception('Server error');

      final result = await controller.checkCountListBlog('cat-error');

      expect(result, isEmpty);
    });

    test('passes page and pageSize correctly', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 2);

      await controller.checkCountListBlog('my-slug', page: 3, pageSize: 5);

      expect(fakeRepo.lastPage, 3);
    });
  });

  // ── refreshBlogContent ──────────────────────────────────────────────────────
  group('CultureController - refreshBlogContent', () {
    test('sets currentCategorySlug', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 2);

      await controller.refreshBlogContent(categorySlug: 'van-hoa');

      expect(controller.currentCategorySlug, 'van-hoa');
    });

    test('resets currentPage to 1', () async {
      controller.currentPage = 5;
      fakeRepo.listBannerResult = _feedResponse(postCount: 3);

      await controller.refreshBlogContent(categorySlug: 'van-hoa');

      // After refresh, currentPage stays at 1 (getBlogContent doesn't auto-increment)
      expect(controller.currentPage, 1);
    });

    test('resets isLastPage to false', () async {
      controller.isLastPage = true;
      // Return exactly pageSize (10) posts across 2 pages so isLastPage stays false
      fakeRepo.listBannerResult = _feedResponse(postCount: 10, totalPages: 2);

      await controller.refreshBlogContent(categorySlug: 'van-hoa');

      expect(controller.isLastPage, isFalse);
    });

    test('isLoading returns to false after completion', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 2);

      await controller.refreshBlogContent(categorySlug: 'van-hoa');

      expect(controller.isLoading.value, isFalse);
    });

    test('success: populates listContent', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 4);

      await controller.refreshBlogContent(categorySlug: 'tin-tuc');

      expect(controller.listContent.length, 4);
      expect(controller.listContent.first.title, 'Bài viết 1');
    });

    test('error: isLoading is reset to false', () async {
      fakeRepo.listBannerException = Exception('Error');

      await expectLater(
        controller.refreshBlogContent(categorySlug: 'van-hoa'),
        completes,
      );

      expect(controller.isLoading.value, isFalse);
    });
  });

  // ── loadMoreBlogContent ─────────────────────────────────────────────────────
  group('CultureController - loadMoreBlogContent', () {
    test('does nothing if isLastPage is true', () async {
      controller.currentCategorySlug = 'van-hoa';
      controller.isLastPage = true;

      await controller.loadMoreBlogContent();

      expect(fakeRepo.getListBannerWpCalled, isFalse);
    });

    test('does nothing if currentCategorySlug is null', () async {
      controller.isLastPage = false;
      // currentCategorySlug remains null

      await controller.loadMoreBlogContent();

      expect(fakeRepo.getListBannerWpCalled, isFalse);
    });

    test('increments currentPage and fetches more content', () async {
      controller.currentCategorySlug = 'van-hoa';
      controller.isLastPage = false;
      controller.currentPage = 1;
      fakeRepo.listBannerResult = _feedResponse(postCount: 3, totalPages: 3);

      await controller.loadMoreBlogContent();

      expect(controller.currentPage, 2);
      expect(fakeRepo.getListBannerWpCalled, isTrue);
    });

    test('appends posts to existing listContent', () async {
      // 10 posts (= pageSize), totalPages=2  => isLastPage stays false after page 1
      fakeRepo.listBannerResult = _feedResponse(postCount: 10, totalPages: 2);
      await controller.refreshBlogContent(categorySlug: 'van-hoa');
      expect(controller.listContent.length, 10);
      expect(controller.isLastPage, isFalse);

      // Load more
      fakeRepo.listBannerResult = _feedResponse(postCount: 3, totalPages: 2);
      await controller.loadMoreBlogContent();

      expect(controller.listContent.length, 13);
    });
  });

  // ── getBlogContent ──────────────────────────────────────────────────────────
  group('CultureController - getBlogContent', () {
    setUp(() {
      controller.currentCategorySlug = 'test-slug';
    });

    test('refresh=true: replaces listContent', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 5, totalPages: 1);
      await controller.getBlogContent(page: 1, isRefresh: true);

      // Second refresh replaces
      fakeRepo.listBannerResult = _feedResponse(postCount: 2, totalPages: 1);
      await controller.getBlogContent(page: 1, isRefresh: true);

      expect(controller.listContent.length, 2);
    });

    test('refresh=false: appends to listContent', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 5, totalPages: 2);
      await controller.getBlogContent(page: 1, isRefresh: true);

      fakeRepo.listBannerResult = _feedResponse(postCount: 3, totalPages: 2);
      await controller.getBlogContent(page: 2, isRefresh: false);

      expect(controller.listContent.length, 8);
    });

    test('sets isLastPage=true when fewer posts than pageSize', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 5, totalPages: 1); // pageSize=10, 5 < 10

      await controller.getBlogContent(page: 1, isRefresh: true);

      expect(controller.isLastPage, isTrue);
    });

    test('sets isLastPage=false when posts equal pageSize', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 10, totalPages: 3);

      await controller.getBlogContent(page: 1, isRefresh: true);

      expect(controller.isLastPage, isFalse);
    });

    test('sets isLastPage=true when page >= totalPages', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 10, totalPages: 2, page: 2);

      await controller.getBlogContent(page: 2, isRefresh: false);

      expect(controller.isLastPage, isTrue);
    });

    test('error + refresh=true: isLoading is reset to false', () async {
      fakeRepo.listBannerException = Exception('Error');

      await expectLater(
        controller.getBlogContent(page: 1, isRefresh: true),
        completes,
      );

      expect(controller.isLoading.value, isFalse);
    });

    test('error + refresh=false: does not crash', () async {
      fakeRepo.listBannerException = Exception('Load more error');

      await expectLater(
        controller.getBlogContent(page: 2, isRefresh: false),
        completes,
      );
    });
  });

  // ── clearData ───────────────────────────────────────────────────────────────
  group('CultureController - clearData', () {
    test('clears listContent', () async {
      fakeRepo.listBannerResult = _feedResponse(postCount: 3, totalPages: 1);
      await controller.refreshBlogContent(categorySlug: 'van-hoa');
      expect(controller.listContent, isNotEmpty);

      controller.clearData();

      expect(controller.listContent, isEmpty);
    });

    test('clears listCulture', () async {
      fakeRepo.listBlogResult = _cultureModel(count: 3);
      await controller.getListBlog();
      expect(controller.listCulture, isNotEmpty);

      controller.clearData();

      expect(controller.listCulture, isEmpty);
    });

    test('resets currentCategorySlug to null', () {
      controller.currentCategorySlug = 'van-hoa';

      controller.clearData();

      expect(controller.currentCategorySlug, isNull);
    });

    test('resets currentPage to 1', () {
      controller.currentPage = 5;

      controller.clearData();

      expect(controller.currentPage, 1);
    });

    test('resets isLastPage to false', () {
      controller.isLastPage = true;

      controller.clearData();

      expect(controller.isLastPage, isFalse);
    });

    test('resets isLoading to false', () {
      controller.isLoading.value = true;

      controller.clearData();

      expect(controller.isLoading.value, isFalse);
    });
  });
}
