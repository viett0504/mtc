import 'dart:convert';

import 'package:base_getx/presentation/organization/widgets/tree_widget.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/profile/controller.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:graphview/GraphView.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController _controller;
  final _builder = BuchheimWalkerConfiguration();

  @override
  void initState() {
    _controller = ProfileController();
    if (Get.isRegistered<ProfileController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _builder
      ..siblingSeparation = (30)
      ..levelSeparation = (40)
      ..subtreeSeparation = (40)
      ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;
    _controller.getUserInfo();
    super.initState();
  }

  Widget _buildHeader() => Builder(
        builder: (context) {
          final width = MediaQuery.sizeOf(context).width;
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.defaultGradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: ClipOval(
                          child: (_controller.userImgBytes.value != null)
                              ? Image.memory(
                                  _controller.userImgBytes.value!,
                                  fit: BoxFit.fill,
                                  width: width / 4,
                                  height: width / 4,
                                  errorBuilder: (_, object, stackTrace) => _buildDefaultAvatar(width),
                                )
                              : _buildDefaultAvatar(width),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _controller.user.name,
                              style: TextStyles.heading2.copyWith(color: Colors.white),
                            ),
                            const SizedBox(
                              height: 6,
                            ),
                            Text(
                              _controller.user.jobId?.name ?? '',
                              style: TextStyles.caption.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(
                              height: 3,
                            ),
                            Text(
                              _controller.user.privateEmail ?? '',
                              style: TextStyles.caption.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );

  /// Widget Section Header với icon
  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyles.heading2.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  /// Widget Info Row (key-value)
  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: AppColors.divider.withOpacity(0.5), width: 0.5),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyles.bodyText.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              value.isEmpty ? '---' : value,
              textAlign: TextAlign.right,
              style: TextStyles.bodyText.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Widget Card chứa thông tin
  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfo() {
    return Obx(() {
      final user = _controller.user;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📋 THÔNG TIN CÔNG VIỆC
          _buildSectionHeader('Thông tin công việc', Icons.work_outline),
          _buildInfoCard([
            _buildInfoRow('Mã nhân viên', user.code ?? ''),
            _buildInfoRow('Số BHXH', user.insuranceId ?? '', isLast: true),
          ]),

          // 👤 THÔNG TIN CÁ NHÂN
          _buildSectionHeader('Thông tin cá nhân', Icons.person_outline),
          _buildInfoCard([
            _buildInfoRow('Ngày sinh', user.birthday?.fromDateString() ?? ''),
            _buildInfoRow('Nơi sinh', user.placeOfBirth ?? ''),
            _buildInfoRow(
              'Giới tính',
              user.gender == 'male'
                  ? 'Nam'
                  : user.gender == 'female'
                      ? 'Nữ'
                      : '',
            ),
            _buildInfoRow('Dân tộc', user.ethnicity ?? ''),
            _buildInfoRow('Tôn giáo', user.religion ?? '', isLast: true),
          ]),

          // 🆔 GIẤY TỜ TÙY THÂN
          _buildSectionHeader('Giấy tờ tùy thân', Icons.badge_outlined),
          _buildInfoCard([
            _buildInfoRow('CMND/CCCD', user.identificationId ?? ''),
            _buildInfoRow('Ngày cấp', user.dateIdentification?.fromDateString() ?? ''),
            _buildInfoRow('Nơi cấp', user.placeIdentification ?? '', isLast: true),
          ]),

          // 🛂 HỘ CHIẾU
          if (user.passportId?.isNotEmpty ?? false) ...[
            _buildSectionHeader('Hộ chiếu', Icons.flight_outlined),
            _buildInfoCard([
              _buildInfoRow('Số hộ chiếu', user.passportId ?? ''),
              _buildInfoRow('Quốc tịch', user.countryId?.name ?? '', isLast: true),
            ]),
          ],

          // 📍 ĐỊA CHỈ
          _buildSectionHeader('Địa chỉ', Icons.home_outlined),
          _buildInfoCard([
            _buildInfoRow('Địa chỉ thường trú', user.regularAddress ?? '', isLast: true),
          ]),

          const SizedBox(height: 32),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        'Hồ sơ cơ bản',
        actions: [],
        backgroundColor: AppColors.primary,
        borderRadius: BorderRadius.zero,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar(double width) {
    return Container(
      color: Colors.white,
      width: width / 4,
      height: width / 4,
      child: Icon(Icons.person, size: width / 5),
    );
  }
}
