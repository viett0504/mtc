// ============= news_page.dart =============
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/presentation/news_detail/controller.dart';
import 'package:base_getx/presentation/news_detail/widgets/circular_progress_with_logo.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

class NewsPage extends StatefulWidget {
  final BlogFeedPost news;
  const NewsPage({super.key, required this.news});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> with AutomaticKeepAliveClientMixin {
  late final NewsController _controller;

  // Giữ state khi navigate sang trang khác và quay lại
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    // Kiểm tra dữ liệu hợp lệ
    if (widget.news.url == null || widget.news.url!.isEmpty) {
      //   debugPrint('[NewsPage] CẢNH BÁO: URL không hợp lệ cho blog ${widget.news.id}');
      return;
    }

    // Tạo controller với tag unique dựa trên blogId
    // Mỗi blog sẽ có controller riêng
    _controller = Get.put(
      NewsController(),
      tag: widget.news.id.toString(),
    );

    // Lưu URL vào storage ngay khi mở trang (để offline access)
    if (widget.news.id != null) {
      _controller.saveUrlToCache(widget.news.id!, widget.news.url!);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required cho AutomaticKeepAliveClientMixin

    // Kiểm tra URL hợp lệ trước khi render
    if (widget.news.url == null || widget.news.url!.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: const CustomAppBar('Chi tiết bài viết'),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'URL không hợp lệ',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Không thể tải nội dung bài viết',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // debugPrint('[NewsPage] Mở bài viết: ${widget.news.url}');

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar('Chi tiết bài viết'),
      body: Container(
        margin: const EdgeInsets.symmetric(vertical: 0),
        child: CustomWebview(
          url: widget.news.url!,
          blogId: widget.news.id ?? 0,
        ),
      ),
    );
  }

  @override
  void dispose() {
    // KHÔNG delete controller để giữ cache hoạt động
    // Controller sẽ tự dọn dẹp khi không còn được sử dụng
    super.dispose();
  }
}

class CustomWebview extends StatefulWidget {
  final String url;
  final int blogId;

  const CustomWebview({
    super.key,
    required this.url,
    required this.blogId,
  });

  @override
  State<CustomWebview> createState() => _CustomWebviewState();
}

class _CustomWebviewState extends State<CustomWebview> with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  late final WebViewController _webViewController;
  late final NewsController _controller;

  // Flag để biết WebView có được load từ cache không
  bool _isFromCache = false;

  // Flag để kiểm tra widget đã dispose chưa
  bool _isDisposed = false;

  // Observable cho loading progress và fade animation
  final RxDouble _loadingProgress = 0.0.obs;
  final RxDouble _fadeOpacity = 0.0.obs;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    // Đăng ký observer để theo dõi lifecycle của app
    WidgetsBinding.instance.addObserver(this);

    // Lấy controller tương ứng với blogId
    _controller = Get.find<NewsController>(tag: widget.blogId.toString());

    // Khởi tạo WebView
    _initializeWebView();
  }

  /// Khởi tạo WebView (từ cache hoặc tạo mới)
  void _initializeWebView() {
    // Kiểm tra xem đã có WebView cache chưa
    final cachedController = _controller.getCachedWebView(widget.blogId);

    if (cachedController != null) {
      // ===== CASE 1: Sử dụng WebView đã cache =====
      _webViewController = cachedController;
      _isFromCache = true;

      // Đã load xong rồi, không cần loading
      _controller.isLoadingWeb.value = false;
      _loadingProgress.value = 1.0;
      _fadeOpacity.value = 1.0;

      //   debugPrint('[WebView] Sử dụng WebView đã cache cho blog ${widget.blogId}');
    } else {
      // ===== CASE 2: Tạo WebView mới =====
      _controller.isLoadingWeb.value = true;
      _loadingProgress.value = 0.0;
      _fadeOpacity.value = 0.0;

      // Tạo WebView mới
      _webViewController = _createNewWebViewController();

      // Lưu vào cache để lần sau sử dụng
      _controller.cacheWebView(widget.blogId, _webViewController);

      //   debugPrint('[WebView] Tạo WebView mới cho blog ${widget.blogId}');
    }
  }

  /// Tạo WebViewController mới với đầy đủ config
  WebViewController _createNewWebViewController() {
    late final PlatformWebViewControllerCreationParams params;

    // ===== iOS/macOS Configuration =====
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        // Cho phép play video inline (không fullscreen)
        allowsInlineMediaPlayback: true,
        // Không cần user action để play media
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      // ===== Android Configuration =====
      params = const PlatformWebViewControllerCreationParams();
    }

    // Tạo controller từ params
    final controller = WebViewController.fromPlatformCreationParams(params);

    // ===== Cấu hình chung cho WebView =====
    controller
      // Cho phép chạy JavaScript
      ..setJavaScriptMode(JavaScriptMode.unrestricted)

      // Màu nền khi loading
      ..setBackgroundColor(const Color(0xFFF4F6F8))

      // Cấu hình navigation delegate để handle các event
      ..setNavigationDelegate(
        NavigationDelegate(
          // ===== Event: Loading progress =====
          onProgress: (int progress) {
            if (_isDisposed) return;

            // Cập nhật progress bar (0.0 -> 1.0)
            _loadingProgress.value = progress / 100.0;

            // Bắt đầu fade in khi đạt 70% (smooth transition)
            if (progress >= 70 && _fadeOpacity.value < 1.0) {
              _fadeOpacity.value = ((progress - 70) / 30).clamp(0.0, 1.0);
            }
          },

          // ===== Event: Bắt đầu load trang =====
          onPageStarted: (String url) {
            if (_isDisposed) return;

            // Reset trạng thái loading
            _controller.isLoadingWeb.value = true;
            _loadingProgress.value = 0.0;
            _fadeOpacity.value = 0.0;

            // debugPrint('[WebView] Bắt đầu load: $url');
          },

          // ===== Event: Load trang xong =====
          onPageFinished: (String url) {
            if (_isDisposed) return;

            // Fade in hoàn toàn
            _fadeOpacity.value = 1.0;

            // Delay một chút để smooth transition
            Future.delayed(const Duration(milliseconds: 200), () {
              if (!_isDisposed && mounted) {
                _controller.isLoadingWeb.value = false;
                _loadingProgress.value = 1.0;
                // debugPrint('[WebView] Hoàn thành load: $url');
              }
            });
          },

          // ===== Event: Lỗi khi load resource =====
          onWebResourceError: (WebResourceError error) {
            // Chỉ handle lỗi của main frame (không phải sub-resource)
            if (error.isForMainFrame ?? false) {
              //   debugPrint('[WebView] Lỗi: ${error.description}');
              if (!_isDisposed) {
                _controller.isLoadingWeb.value = false;
              }
            }
          },

          // ===== Event: HTTP error =====
          onHttpError: (HttpResponseError error) {
            // debugPrint('[WebView] HTTP Error: ${error.response?.statusCode}');
          },
        ),
      );

    // ===== Android Specific Optimizations =====
    if (controller.platform is AndroidWebViewController) {
      final androidController = controller.platform as AndroidWebViewController;

      androidController
        // Không cần user gesture để play media
        ..setMediaPlaybackRequiresUserGesture(false)

        // Từ chối yêu cầu geolocation (tránh popup)
        ..setGeolocationPermissionsPromptCallbacks(
          onShowPrompt: (request) async {
            return const GeolocationPermissionsResponse(
              allow: false,
              retain: false,
            );
          },
        );
    }

    // ===== Load URL =====
    final fullUrl = widget.url;
    controller.loadRequest(Uri.parse(fullUrl));
    // debugPrint('[WebView] Đang load URL: $fullUrl');

    return controller;
  }

  /// Handle app lifecycle (foreground/background)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Chỉ handle cho Android (iOS tự động handle)
    if (_webViewController.platform is AndroidWebViewController) {
      if (state == AppLifecycleState.paused) {
        // App vào background -> pause WebView (tiết kiệm pin/CPU)
        // androidController.pause();
        // debugPrint('[WebView] Đã pause WebView');
      } else if (state == AppLifecycleState.resumed) {
        // App quay lại foreground -> resume WebView
        // androidController.resume();
        // debugPrint('[WebView] Đã resume WebView');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required cho AutomaticKeepAliveClientMixin

    return Stack(
      children: [
        // ===== WebView chính với smooth fade-in animation =====
        Obx(
          () => AnimatedOpacity(
            opacity: _fadeOpacity.value,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: WebViewWidget(
              controller: _webViewController,
            ),
          ),
        ),

        // ===== Loading overlay (hiển thị khi đang load) =====
        Obx(() {
          // Chỉ hiển thị loading khi:
          // 1. Đang load (_controller.isLoadingWeb.value = true)
          // 2. Không phải từ cache (_isFromCache = false)
          if (_controller.isLoadingWeb.value && !_isFromCache) {
            return AnimatedOpacity(
              // Opacity ngược với fadeOpacity của WebView (fade out khi WebView fade in)
              opacity: 1.0 - _fadeOpacity.value,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: const Color(0xFFF4F6F8),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Progress bar component
                      SleekHorizontalProgress(
                        progress: _loadingProgress.value,
                        primaryColor: AppColors.primary,
                        secondaryColor: Colors.purple,
                      ),
                      const SizedBox(height: 16),

                      // Hiển thị % loading
                      Obx(
                        () => Text(
                          '${(_loadingProgress.value * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // Không loading -> return empty widget
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  @override
  void dispose() {
    _isDisposed = true;

    // Hủy đăng ký observer
    WidgetsBinding.instance.removeObserver(this);

    // Close Rx streams
    _loadingProgress.close();
    _fadeOpacity.close();

    // KHÔNG dispose WebViewController để giữ cache hoạt động
    // WebView sẽ được tái sử dụng khi quay lại trang này

    super.dispose();
  }
}
