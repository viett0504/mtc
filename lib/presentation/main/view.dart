import 'dart:convert';
import 'dart:math' as math;
import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/common/utils/app_handler.dart';
import 'package:base_getx/config/notification/fcm_helper.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/update_app/remote_config_service.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/main.dart';
import 'package:base_getx/modules/logs/shake_detector.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:base_getx/presentation/home/view.dart';
import 'package:base_getx/presentation/account/account.dart';
import 'package:base_getx/config/notification/notification_router_helper.dart';
import 'package:base_getx/presentation/main/custome/customize_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class MainPage extends StatefulWidget {
  final Widget? child;

  const MainPage({super.key, this.child});

  static void toggleTabBar(BuildContext context, bool isVisible) {
    final state = context.findAncestorStateOfType<_MainPageState>();
    state?._toggleTabBarVisibility(isVisible);
  }

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with WidgetsBindingObserver, TickerProviderStateMixin {
  late final MainController _mainController;
  late final HomeController _homeController;
  late AnimationController _snowController;

  bool _showTabBar = true;
  bool _isInitialized = false;

  // ==================== SNOW EFFECT TOGGLE ====================
  // static const bool _enableSnowEffect = true;

  // Tự động điều chỉnh số lượng dựa trên màn hình
  // late int _snowflakeCount;
  late List<_SnowflakeData> _snowflakeDataList;
  final bool _snowInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeControllers();
    _setupPostFrameCallbacks();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Khởi tạo snow effect sau khi MediaQuery đã sẵn sàng
    // if (_enableSnowEffect && !_snowInitialized) {
    //   _snowInitialized = true;
    //   _snowflakeCount = _getOptimalSnowflakeCount();
    //   _snowflakeDataList = List.generate(
    //     _snowflakeCount,
    //     (i) => _SnowflakeData.random(i),
    //   );
    //   _initializeSnowAnimation();
    // }
  }

  // ==================== OPTIMAL SNOWFLAKE COUNT ====================
  int _getOptimalSnowflakeCount() {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    // Tablet/High-end devices
    if (width > 600) return 30;

    // Mid-range devices
    if (width > 400) return 20;

    // Low-end/small devices
    return 15;
  }

  // ==================== SNOW ANIMATION INITIALIZATION ====================
  void _initializeSnowAnimation() {
    _snowController = AnimationController(
      duration: const Duration(seconds: 12), // Tăng duration để mượt hơn
      vsync: this,
    )..repeat();
  }

  // ==================== INITIALIZATION ====================
  void _initializeControllers() {
    if (Get.isRegistered<MainController>()) {
      _mainController = Get.find<MainController>();
    } else {
      _mainController = Get.put(MainController());
    }

    if (Get.isRegistered<HomeController>()) {
      _homeController = Get.find<HomeController>();
    } else {
      _homeController = Get.put(HomeController());
    }
  }

  void _setupPostFrameCallbacks() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isInitialized) return;
      _isInitialized = true;

      _setupShakeDetector();
      _handlePendingNotification();
    });
  }

  // ==================== SHAKE DETECTOR ====================
  void _setupShakeDetector() {
    if (AppHandler.shouldShowLogs) {
      try {
        ShakeDetector.start(context);
        debugPrint('Shake detector started');
      } catch (e) {
        debugPrint('Failed to start shake detector: $e');
      }
    }
  }

  // ==================== NOTIFICATION HANDLING ====================
  void _handlePendingNotification() {
    final data = FcmHelper.pendingInitialNotificationData;
    if (data == null) return;

    try {
      FcmHelper.pendingInitialNotificationData = null;
      _mainController.navigateTo(0);

      Future.delayed(const Duration(milliseconds: 300), () {
        NotificationRouterHelper.handleNotificationFromMap(data);
      });

      debugPrint('Pending notification handled');
    } catch (e) {
      debugPrint('Error handling pending notification: $e');
    }
  }

  // ==================== PASSWORD CHANGE LISTENER ====================
  // No longer needed here, moved to MainController
  // void _setupPasswordChangeListener() { ... }

  // ==================== TAB BAR CONTROL ====================
  void _toggleTabBarVisibility(bool isVisible) {
    if (_showTabBar != isVisible) {
      setState(() => _showTabBar = isVisible);
    }
  }

  // ==================== LIFECYCLE ====================
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      _mainController.refreshFaceData();
      _homeController.refreshNotificationCount();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // if (_enableSnowEffect && _snowInitialized) {
    //   _snowController.dispose();
    // }
    super.dispose();
  }

  // ==================== OPTIMIZED SNOWFLAKE BUILDER ====================
  Widget _buildSnowflake(int index) {
    final data = _snowflakeDataList[index];

    return AnimatedBuilder(
      animation: _snowController,
      builder: (context, child) {
        final progress = (_snowController.value + data.delay) % 1.0;

        // Đơn giản hóa tính toán - tránh sin/cos phức tạp
        final driftX = (progress * data.driftSpeed * 0.3) % 1.0;
        final driftY = (progress * data.driftSpeed) % 1.0;

        final finalX = (data.startX + driftX) % 1.0;
        final finalY = (data.startY + driftY) % 1.0;

        // Opacity đơn giản hơn - tránh tính toán sin phức tạp
        double opacity;
        if (progress < 0.1) {
          opacity = progress * 7; // Fade in
        } else if (progress > 0.9) {
          opacity = (1.0 - progress) * 10; // Fade out
        } else {
          opacity = 0.7; // Stable opacity
        }

        final screenSize = MediaQuery.sizeOf(context);

        return Positioned(
          left: screenSize.width * finalX,
          top: screenSize.height * finalY,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: child!, // Dùng cached child
          ),
        );
      },
      child: _buildSnowflakeWidget(data), // Build widget theo type
    );
  }

  // ==================== BUILD SNOWFLAKE WIDGET BY TYPE ====================
  Widget _buildSnowflakeWidget(_SnowflakeData data) {
    switch (data.type) {
      case 0:
        // Bông tuyết icon
        return Icon(
          Icons.ac_unit,
          size: data.size,
          color: const Color(0xFF88D2F2),
          shadows: const [
            Shadow(
              color: Colors.black26,
              offset: Offset(1, 1),
              blurRadius: 2,
            ),
          ],
        );

      case 1:
        // Chấm tròn lớn
        return Container(
          width: data.size,
          height: data.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF88D2F2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF88D2F2).withOpacity(0.3),
                blurRadius: 3,
                spreadRadius: 1,
              ),
            ],
          ),
        );

      case 2:
        // Chấm tròn nhỏ
        return Container(
          width: data.size,
          height: data.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF88D2F2),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.shade100.withOpacity(0.2),
                blurRadius: 2,
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final screenWidth = size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;

    final useNewFaceCheckin = injector<RemoteConfigService>().useNewFaceCheckin.value;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF4A4A4A),
      body: Stack(
        children: [
          // Main content
          Obx(
            () => IndexedStack(
              index: _mainController.index,
              children: const [
                HomePage(),
                AccountPage(),
              ],
            ),
          ),

          // ==================== OPTIMIZED SNOW EFFECT LAYER ====================
          // if (_enableSnowEffect && _snowInitialized)
          //   IgnorePointer(
          //     child: Stack(
          //       children: List.generate(
          //         _snowflakeCount,
          //         (index) => _buildSnowflake(index),
          //       ),
          //     ),
          //   ),
        ],
      ),
      bottomNavigationBar: _showTabBar
          ? _customBottomBar(
              context: context,
              isTablet: isTablet,
              isSmallScreen: isSmallScreen,
              useNewFaceCheckin: useNewFaceCheckin,
            )
          : null,
    );
  }

  // ==================== BOTTOM NAV CUSTOM ====================
  Widget _customBottomBar({
    required BuildContext context,
    required bool isTablet,
    required bool isSmallScreen,
    required bool useNewFaceCheckin,
  }) {
    final bottomHeight = isTablet ? 90.0 : 80.0;
    final centerButtonSize = isTablet ? 65.0 : 55.0;

    const activeColor = Color(0xFF8B3D3D);
    const inactiveColor = Color(0xFF9E9E9E);

    return SizedBox(
      height: bottomHeight + centerButtonSize / 2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.13),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: BNBCustomPainter(),
                child: SizedBox(height: bottomHeight),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Obx(
              () => SizedBox(
                height: bottomHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _mainController.navigateTo(0),
                        behavior: HitTestBehavior.opaque,
                        child: _buildHomeTab(
                          isActive: _mainController.index == 0,
                          isTablet: isTablet,
                          isSmallScreen: isSmallScreen,
                          activeColor: activeColor,
                          inactiveColor: inactiveColor,
                        ),
                      ),
                    ),
                    SizedBox(width: centerButtonSize),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _mainController.navigateTo(1),
                        behavior: HitTestBehavior.opaque,
                        child: _buildProfileTab(
                          isActive: _mainController.index == 1,
                          isTablet: isTablet,
                          isSmallScreen: isSmallScreen,
                          activeColor: activeColor,
                          inactiveColor: inactiveColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomHeight - centerButtonSize + 20,
            child: _buildCenterButton(
              useNewFaceCheckin: useNewFaceCheckin,
              centerButtonSize: centerButtonSize,
              isTablet: isTablet,
              activeColor: activeColor,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== CENTER BUTTON ====================
  Widget _buildCenterButton({
    required bool useNewFaceCheckin,
    required double centerButtonSize,
    required bool isTablet,
    required Color activeColor,
  }) {
    return GestureDetector(
      onTap: () => _handleCenterButtonTap(useNewFaceCheckin),
      child: Container(
        width: centerButtonSize,
        height: centerButtonSize,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8D2929).withOpacity(0.15),
              spreadRadius: 3,
            ),
          ],
        ),
        child: Center(
          child: SvgPicture.asset(
            Assets.images.icons.icHomeCamera.path,
            width: isTablet ? 28 : 24,
            height: isTablet ? 28 : 24,
            color: activeColor,
          ),
        ),
      ),
    );
  }

  void _handleCenterButtonTap(bool useNewFaceCheckin) {
    final route = !useNewFaceCheckin ? Routes.checkInPage : Routes.faceCheckInLegacy; //!

    Get.toNamed(
      route,
      arguments: {
        'registerFace': false,
        'listCompany': _homeController.preferenceSource.listCompany,
      },
    );
  }

  // ==================== TAB BUILDERS ====================
  Widget _buildHomeTab({
    required bool isActive,
    required bool isTablet,
    required bool isSmallScreen,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    final iconSize = isTablet ? 28.0 : (isSmallScreen ? 22.0 : 26.0);
    final fontSize = isTablet ? 15.0 : (isSmallScreen ? 11.0 : 13.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          isActive ? Assets.images.icons.icHome.path : Assets.images.icons.icHomeUnSelect.path,
          width: iconSize,
          height: iconSize,
          color: isActive ? activeColor : inactiveColor,
        ),
        const SizedBox(height: 4),
        Text(
          "Trang chủ",
          style: TextStyle(
            color: isActive ? activeColor : inactiveColor,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab({
    required bool isActive,
    required bool isTablet,
    required bool isSmallScreen,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    final iconSize = isTablet ? 32.0 : (isSmallScreen ? 24.0 : 28.0);
    final fontSize = isTablet ? 15.0 : (isSmallScreen ? 11.0 : 13.0);
    final personIconSize = isTablet ? 18.0 : (isSmallScreen ? 13.0 : 15.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Obx(
          () => Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? activeColor : Colors.grey.shade300,
              border: isActive ? Border.all(color: activeColor, width: 2) : null,
            ),
            child: _mainController.userImgBytes.value == null
                ? Icon(
                    Icons.person,
                    color: isActive ? Colors.white : Colors.grey,
                    size: personIconSize,
                  )
                : ClipOval(
                    child: Image.memory(
                      _mainController.userImgBytes.value!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.person,
                        color: isActive ? Colors.white : Colors.grey,
                        size: personIconSize,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Tài khoản",
          style: TextStyle(
            color: isActive ? activeColor : inactiveColor,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
          ),
        ),
      ],
    );
  }
}

// ==================== SNOWFLAKE DATA CLASS ====================
class _SnowflakeData {
  final double startX;
  final double startY;
  final double delay;
  final double size;
  final double driftSpeed;
  final int type; // 0 = icon bông tuyết, 1 = chấm tròn, 2 = chấm tròn nhỏ

  const _SnowflakeData({
    required this.startX,
    required this.startY,
    required this.delay,
    required this.size,
    required this.driftSpeed,
    required this.type,
  });

  factory _SnowflakeData.random(int seed) {
    final random = math.Random(seed);
    final snowType = random.nextInt(3); // Random 0, 1, hoặc 2

    return _SnowflakeData(
      startX: random.nextDouble(),
      startY: random.nextDouble(),
      delay: random.nextDouble(),
      size: snowType == 0
          ? 8.0 + random.nextDouble() * 4 // Icon: 8-12px
          : snowType == 1
              ? 4.0 + random.nextDouble() * 3 // Chấm tròn: 4-7px
              : 2.0 + random.nextDouble() * 2, // Chấm nhỏ: 2-4px
      driftSpeed: 0.08 + random.nextDouble() * 0.05,
      type: snowType,
    );
  }
}
