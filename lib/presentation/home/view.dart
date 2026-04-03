import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/update_app/check_update_remote_config.dart';
import 'package:base_getx/config/update_app/remote_config_show_dialog.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:base_getx/presentation/home/widget/carousel_banner.dart';
import 'package:base_getx/presentation/home/widget/header_home_widget.dart';
import 'package:base_getx/presentation/home/widget/menu_builder.dart';
import 'package:base_getx/presentation/home/widget/news_grid_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final HomeController _controller;
  late final ScrollController _scrollController;
  late final AnimationController _animationController;
  late final Animation<double> _appBarAnimation;
  late final Animation<double> fabAnimation;

  double _appBarHeight = 0;
  final ValueNotifier<bool> _showFabNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _showAppBarNotifier = ValueNotifier<bool>(false);

  // ==================== KEEP ALIVE ====================
  @override
  bool get wantKeepAlive => true; // Giữ state khi switch tabs

  // ==================== LIFECYCLE ====================
  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupAnimations();
    _setupPostFrameCallbacks();
  }

  void _initializeControllers() {
    _scrollController = ScrollController();

    // Khởi tạo hoặc lấy HomeController đã có
    if (Get.isRegistered<HomeController>()) {
      _controller = Get.find<HomeController>();
    } else {
      _controller = Get.put(HomeController());
    }

    _scrollController.addListener(_scrollListener);
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _appBarAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );

    fabAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );
  }

  void _setupPostFrameCallbacks() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUpdates();
      _calculateAppBarHeight();
    });
  }

  void _checkUpdates() {
    try {
      checkUpdateFromRemoteConfig(context);
      checkRemoteConfigDialog(context);
    } catch (e) {
      debugPrint(' Error checking updates: $e');
    }
  }

  void _calculateAppBarHeight() {
    final mediaQuery = MediaQuery.of(context);
    final padding = mediaQuery.padding;

    setState(() {
      _appBarHeight = kToolbarHeight + padding.top;
    });
  }

  // ==================== SCROLL HANDLING ====================
  void _scrollListener() {
    const double appBarThreshold = 200;
    const double fabThreshold = 300;

    final offset = _scrollController.offset;

    // Xử lý AppBar với animation mượt mà
    if (offset > appBarThreshold && !_showAppBarNotifier.value) {
      _showAppBarNotifier.value = true;
      _animationController.forward();
    } else if (offset <= appBarThreshold && _showAppBarNotifier.value) {
      _showAppBarNotifier.value = false;
      _animationController.reverse();
    }

    // Xử lý FAB
    if (offset > fabThreshold && !_showFabNotifier.value) {
      _showFabNotifier.value = true;
    } else if (offset <= fabThreshold && _showFabNotifier.value) {
      _showFabNotifier.value = false;
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  // ==================== REFRESH ====================
  Future<void> _onRefresh() async {
    await _controller.refreshAllData();
  }

  // ==================== CLEANUP ====================
  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    _animationController.dispose();
    _showFabNotifier.dispose();
    _showAppBarNotifier.dispose();
    super.dispose();
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final isLargeScreen = screenSize.width > 600;
    final double verticalPadding = isLargeScreen ? 16.0 : 8.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBodyBehindAppBar: true,
        appBar: _buildAnimatedAppBar(),
        body: Obx(() {
          // Hiển thị loading khi lần đầu load data
          //   if (!_controller.hasLoadedInitialData.value && _controller.isLoadingNews.value) {
          //     return _buildLoadingScreen();
          //   }

          // Hiển thị error nếu có
          if (_controller.newsLoadError.value != null || _controller.locationsLoadError.value != null) {
            return _buildErrorScreen();
          }

          // Hiển thị nội dung chính
          return _buildMainContent(verticalPadding, isLargeScreen);
        }),
        floatingActionButton: ValueListenableBuilder<bool>(
          valueListenable: _showFabNotifier,
          builder: (context, show, child) => _buildFloatingActionButton(isLargeScreen, show),
        ),
      ),
    );
  }

  // ==================== APP BAR ====================
  PreferredSize _buildAnimatedAppBar() {
    return PreferredSize(
      preferredSize: Size.fromHeight(_appBarHeight),
      child: AnimatedBuilder(
        animation: _appBarAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -_appBarHeight * (1 - _appBarAnimation.value)),
            child: Opacity(
              opacity: _appBarAnimation.value,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1 * _appBarAnimation.value),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: kToolbarHeight,
                    child: Stack(
                      children: [
                        const Center(
                          child: Text(
                            'THINH CUONG',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              letterSpacing: 6,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: _buildNotificationButton(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: Colors.white,
          ),
          onPressed: () async {
            await _controller.refreshNotificationCount();
            Get.toNamed('/notifications');
          },
        ),

        Obx(() => _buildNotificationBadge(_controller.notificationCount.value)),
      ],
    );
  }

  Widget _buildNotificationBadge(int count) {
    if (count <= 0) return const SizedBox.shrink();

    final displayCount = count > 9 ? '9+' : count.toString();

    return Positioned(
      right: 8,
      top: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        constraints: const BoxConstraints(
          minWidth: 18,
          minHeight: 18,
        ),
        child: Text(
          displayCount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  // ==================== LOADING SCREEN ====================
  Widget _buildLoadingScreen() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
      ),
    );
  }

  // ==================== ERROR SCREEN ====================
  Widget _buildErrorScreen() {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                _controller.newsLoadError.value ?? _controller.locationsLoadError.value ?? 'Có lỗi xảy ra',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== MAIN CONTENT ====================
  Widget _buildMainContent(double verticalPadding, bool isLargeScreen) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppColors.primary,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                const HeaderWidget(),
                CarouselBanner(controller: _controller),
                MenuBuilder(controller: _controller),
              ],
            ),
          ),
          NewsGridWidget(
            controller: _controller,
            scrollController: _scrollController,
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: verticalPadding + 90),
          ),
        ],
      ),
    );
  }

  // ==================== FAB ====================
  Widget _buildFloatingActionButton(bool isLargeScreen, bool show) {
    final double size = isLargeScreen ? 46 : 42;

    return AnimatedScale(
      scale: show ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: show ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: isLargeScreen ? 80.0 : 70.0,
            right: isLargeScreen ? 8.0 : 0.0,
          ),
          child: GestureDetector(
            onTap: _scrollToTop,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: size * 0.68,
                  height: size * 0.68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.35),
                      width: 1.2,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
