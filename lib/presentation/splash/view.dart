import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/sources/services/network_controller.dart';
import 'package:base_getx/presentation/splash/widgets/loading_status_widget.dart';
import 'package:base_getx/presentation/splash/widgets/network_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/presentation/splash/controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final SplashController _controller;
  late AnimationController _animationController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _contentFadeAnimation;

  late final NetworkController _networkController;

  // Cải thiện flag management
  bool _hasNavigated = false;
  bool _authCheckCompleted = false;
  bool _isNavigating = false; // Thêm flag này để tránh race condition
  Worker? _networkWorker; // Lưu trữ worker để dispose sau

  static const Duration _navigationDelay = Duration(milliseconds: 800);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);

    _setupAnimations();
    _initControllers();
    _listenToNetworkChanges();
    _startAuthFlow();
  }

  void _setupAnimations() {
    _logoScaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.7, curve: Curves.easeOutQuart)),
    );

    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.5, curve: Curves.easeIn)));

    _contentFadeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.5, 1.0, curve: Curves.easeIn)));
  }

  void _initControllers() {
    _animationController.forward();

    if (!Get.isRegistered<NetworkController>()) {
      Get.put(NetworkController(), permanent: true);
    }
    _networkController = Get.find<NetworkController>();

    if (Get.isRegistered<SplashController>()) {
      _controller = Get.find<SplashController>();
    } else {
      _controller = Get.put(SplashController());
    }
  }

  void _listenToNetworkChanges() {
    // Lưu worker để dispose sau
    _networkWorker = ever(_networkController.isConnected, (bool isConnected) {
      // Thêm debounce để tránh trigger nhiều lần
      if (isConnected && _authCheckCompleted && !_hasNavigated && !_isNavigating) {
        _startAuthFlow();
      }
    });
  }

  Future<void> _startAuthFlow() async {
    if (_hasNavigated || _isNavigating) return;

    _authCheckCompleted = false;

    try {
      final authenticated = await _controller.checkAuthState();

      // Kiểm tra lại state sau khi async complete
      if (!mounted) return;

      _authCheckCompleted = true;
      _handleAuthResult(authenticated);
    } catch (error) {
      if (!mounted) return;

      _authCheckCompleted = true;

      if (_networkController.isConnected.value && !_hasNavigated && !_isNavigating) {
        await _navigateToLogin();
      }
    }
  }

  Future<void> _handleAuthResult(bool authenticated) async {
    if (_hasNavigated || _isNavigating || !mounted) return;

    if (!_networkController.isConnected.value) {
      return;
    }

    // Đợi animation hoàn thành trước khi navigate
    if (_animationController.status != AnimationStatus.completed) {
      await _animationController.forward();
    }

    await Future.delayed(_navigationDelay);

    // Kiểm tra lại state sau delay
    if (!mounted || _hasNavigated || _isNavigating) return;

    if (authenticated) {
      await _navigateToMain();
    } else {
      await _navigateToLogin();
    }
  }

  Future<void> _navigateToMain() async {
    if (_hasNavigated || _isNavigating || !mounted) return;

    _isNavigating = true;
    _hasNavigated = true;

    // Sử dụng WidgetsBinding để đảm bảo navigate sau khi frame hiện tại render xong
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Get.offAllNamed(Routes.main);
      }
    });
  }

  Future<void> _navigateToLogin() async {
    if (_hasNavigated || _isNavigating || !mounted) return;

    _isNavigating = true;
    _hasNavigated = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Get.offAllNamed(Routes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Đảm bảo background color
      body: Container(
        width: double.infinity,
        height: double.infinity,
        alignment: Alignment.center,
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _logoFadeAnimation,
                  child: ScaleTransition(
                    scale: _logoScaleAnimation,
                    child: child,
                  ),
                );
              },
              child: Image.asset(
                Assets.images.logoMyThinhCuongx05.path,
                scale: 2,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _contentFadeAnimation,
                  child: child,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppConstants.appTitle.toUpperCase(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                  ),
                  const SizedBox(height: 40),
                  const NetworkStatusIndicator(),
                  const SizedBox(height: 20),
                  LoadingStatusWidget(hasNavigated: _hasNavigated),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _networkWorker?.dispose(); // Dispose worker
    _animationController.dispose();
    super.dispose();
  }
}
