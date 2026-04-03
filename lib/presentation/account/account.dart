import 'dart:convert';
import 'dart:ui';
import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/config/update_app/remote_config_service.dart';
import 'package:base_getx/main.dart';
import 'package:base_getx/presentation/account/account_controller.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ==================== MAIN PAGE ====================
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> with AutomaticKeepAliveClientMixin {
  late final AccountController _controller;
  late final MainController _mainController;

  // ==================== KEEP ALIVE ====================
  @override
  bool get wantKeepAlive => true;

  // ==================== LIFECYCLE ====================
  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    // Khởi tạo hoặc lấy AccountController
    if (Get.isRegistered<AccountController>()) {
      _controller = Get.find<AccountController>();
    } else {
      _controller = Get.put(AccountController());
    }

    // Lấy MainController
    _mainController = MainController.call;
  }

  // ==================== REFRESH ====================
  Future<void> _onRefresh() async {
    await Future.wait([
      _controller.getUserInfo(),
      _mainController.refreshUserData(),
    ]);

    if (mounted) {
      Get.showSnackbar(
        const GetSnackBar(
          message: 'Đã cập nhật thông tin',
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 16,
        // backgroundColor: Colors.transparent,
        // elevation: 0,
      ),
      body: Stack(
        children: [
          // Main content
          RefreshIndicator(
            onRefresh: _onRefresh,
            color: AppColors.primary,
            child: Column(
              children: [
                _ProfileHeader(controller: _controller),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: _AccountContent(
                      controller: _controller,
                      mainController: _mainController,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Loading overlay với blur
          Obx(() {
            if (!_mainController.isLoadingInitialData.value) {
              return const SizedBox.shrink();
            }
            return _buildLoadingOverlay();
          }),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
                SizedBox(height: 16),
                Text(
                  'Đang tải thông tin...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== PROFILE HEADER SECTION ====================
class _ProfileHeader extends StatelessWidget {
  final AccountController controller;

  const _ProfileHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(Assets.images.bgrThinhcuong.path),
          fit: BoxFit.cover,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(14),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          children: [
            _ProfileAvatar(controller: controller),
            const SizedBox(width: 16),
            _ProfileInfo(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final AccountController controller;

  const _ProfileAvatar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context).width / 3.5;
    return SizedBox(
      width: size,
      height: size,
      child: Obx(
        () => ClipOval(
          child: _buildAvatar(size),
        ),
      ),
    );
  }

  Widget _buildAvatar(double size) {
    if (controller.userImgBytes.value == null) {
      return _defaultAvatar(size);
    }

    return Image.memory(
      controller.userImgBytes.value!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _defaultAvatar(size),
    );
  }

  Widget _defaultAvatar(double size) {
    return Container(
      color: AppColors.border,
      child: Icon(Icons.person, size: size * 0.6),
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  final AccountController controller;

  const _ProfileInfo({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.user.name,
              style: TextStyles.heading2.copyWith(color: Colors.white),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              controller.user.code ?? '---',
              style: TextStyles.bodyText.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              controller.user.jobId?.name ?? '',
              style: TextStyles.bodyText.copyWith(color: Colors.white),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== MAIN CONTENT SECTION ====================
class _AccountContent extends StatelessWidget {
  final AccountController controller;
  final MainController mainController;

  const _AccountContent({
    required this.controller,
    required this.mainController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),

        // Đăng ký khuôn mặt
        _FaceRegistrationButton(
          controller: controller,
          mainController: mainController,
        ),

        // Thông tin nhân viên
        const _SectionHeader(title: 'THÔNG TIN NHÂN VIÊN'),
        ..._buildInfoSections(),

        // Cài đặt
        const _SectionHeader(title: 'CÀI ĐẶT'),
        // _BiometricAuthSection(controller: controller),
        _ChangePasswordButton(),

        const SizedBox(height: 48),

        // Đăng xuất
        _LogoutButton(controller: controller),
        const SizedBox(height: 16),
        _VersionInfo(controller: controller),
        const SizedBox(height: 120),
      ],
    );
  }

  List<Widget> _buildInfoSections() {
    return [
      Obx(() => _InfoItem('Phòng ban', controller.userLogin.departmentId?.name ?? '---')),
      Obx(() => _InfoItem('Công ty', controller.user.addressId.name ?? '---')),
      Obx(
        () => _InfoItem(
          'Ngày sinh',
          DateFormatterUtil.formatYMD(controller.user.birthday) ?? '---',
        ),
      ),
      Obx(() => _InfoItem('Email công ty', controller.userLogin.email ?? '---')),
      Obx(() => _InfoItem('Số điện thoại', controller.user.mobilePhone ?? '---')),
      Obx(() => _InfoItem('Địa chỉ', controller.user.regularAddress ?? '---')),
      Obx(
        () => _InfoItem(
          'Ngày vào công ty',
          DateFormatterUtil.formatYMD(controller.user.corpJoiningDate) ?? '---',
        ),
      ),
      Obx(() => _InfoItem('Loại hợp đồng', controller.userLogin.contractType ?? '---')),
    ];
  }
}

// ==================== FACE REGISTRATION SECTION ====================
class _FaceRegistrationButton extends StatelessWidget {
  final AccountController controller;
  final MainController mainController;

  const _FaceRegistrationButton({
    required this.controller,
    required this.mainController,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isFaceRegistered = mainController.faceData?.data?.faceIdRegistered ?? false;

      if (isFaceRegistered) return const SizedBox.shrink();

      final useNewFaceCheckin = injector<RemoteConfigService>().useNewFaceCheckin.value;
      final route = !useNewFaceCheckin ? Routes.checkInPage : Routes.faceCheckInLegacy; //!

      return _ActionButton(
        title: 'Đăng ký khuôn mặt',
        onTap: () async {
          final result = await Get.toNamed(
            route,
            arguments: {'registerFace': true, 'listCompany': controller.dbSelect.listCompany},
          );

          // Refresh face data sau khi đăng ký
          if (result == true) {
            await mainController.refreshFaceData();
          }
        },
      );
    });
  }
}

// ==================== SETTINGS SECTION ====================
class _BiometricAuthSection extends StatelessWidget {
  final AccountController controller;

  const _BiometricAuthSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final title = _getBiometricTitle();

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(title, style: TextStyles.bodyText),
            ),
            Switch(
              value: controller.isBiometricEnabled.value,
              onChanged: controller.isCheckingBiometric.value ? null : (value) => controller.toggleBiometric(value),
              activeColor: AppColors.primary,
              activeTrackColor: const Color.fromARGB(255, 174, 40, 40).withOpacity(0.3),
              inactiveThumbColor: AppColors.gray,
              inactiveTrackColor: AppColors.border,
            ),
          ],
        ),
      );
    });
  }

  String _getBiometricTitle() {
    if (controller.isAndroidPlatform.value) {
      return 'Đăng nhập bằng vân tay';
    } else if (controller.isIOSPlatform.value) {
      return 'Đăng nhập bằng Face ID';
    }
    return 'Đăng nhập sinh trắc học';
  }
}

class _ChangePasswordButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _ActionButton(
      title: 'Đổi mật khẩu',
      onTap: () => Get.toNamed(Routes.changePassword),
    );
  }
}

// ==================== ACTION SECTION ====================
class _LogoutButton extends StatelessWidget {
  final AccountController controller;

  const _LogoutButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showLogoutDialog(context),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Text(
          'Đăng xuất',
          style: TextStyles.caption.copyWith(color: AppColors.background),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    CustomDialog.showAlertDialog(
      context,
      title: 'Đăng xuất',
      content: 'Bạn có muốn đăng xuất không?',
      positiveAction: () async {
        await controller.logout();
      },
      negativeAction: () {
        Get.back();
      },
    );
  }
}

class _VersionInfo extends StatelessWidget {
  final AccountController controller;

  const _VersionInfo({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Text(
        controller.versionName,
        style: TextStyles.caption.copyWith(
          color: AppColors.gray,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

// ==================== REUSABLE UI COMPONENTS ====================
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyles.bodyText.copyWith(
          color: AppColors.darkText,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String title;
  final String content;

  const _InfoItem(this.title, this.content);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: TextStyles.bodyText)),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              content,
              style: TextStyles.caption,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? textColor;
  final bool showArrow;

  const _ActionButton({
    required this.title,
    required this.onTap,
    this.backgroundColor = Colors.white,
    this.textColor,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyles.bodyText.copyWith(color: textColor)),
            if (showArrow) const Icon(Icons.chevron_right, size: 24),
          ],
        ),
      ),
    );
  }
}
