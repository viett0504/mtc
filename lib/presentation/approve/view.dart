import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:face_checkin_library/config/style/app_colors.dart';
import 'package:face_checkin_library/config/style/text_styles.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';

class ApprovePage extends StatefulWidget {
  const ApprovePage({super.key});

  @override
  State<ApprovePage> createState() => _ApprovePageState();
}

class _ApprovePageState extends State<ApprovePage> {
  bool? isAllocationShift() {
    var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);

    return (user.applyAllocationShift == 'True') ? true : false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar(
        'Phê duyệt',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            _buildTitle(
              Icons.access_time,
              'Sửa giờ vào/ra',
              () => Get.toNamed(Routes.requestInOutPage, arguments: false),
            ),
            _buildTitle(
              MingCute.open_door_line,
              'Đăng ký nghỉ',
              () => Get.toNamed(Routes.leaveRequest, arguments: false),
            ),
            // (isAllocationShift() ?? true)
            //     ? _buildTitle(
            //   MingCute.open_door_line,
            //   'Đề nghị đổi ca',
            //       () => Get.toNamed(Routes.changeShiftsPage,
            //       arguments: 'manager'),
            // )
            // : const SizedBox.shrink(),
            _buildTitle(
              MingCute.file_new_line,
              'Quản lý OT',
              () => Get.toNamed(Routes.overtime, arguments: false),
            ),
            _buildTitle(
              MingCute.file_locked_line,
              'Đăng ký công tác - Đào Tạo',
              () => Get.toNamed(
                Routes.business,
                arguments: {'isMyRequest': false, 'isWorkFromHome': false},
              ),
            ),
            _buildTitle(
              MingCute.file_locked_line,
              'Đăng ký làm việc tại nhà',
              () => Get.toNamed(
                Routes.business,
                arguments: {'isMyRequest': false, 'isWorkFromHome': true},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(IconData icon, String title, Function() onTap) => Padding(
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
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Icon(
                        icon,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        title,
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
}
