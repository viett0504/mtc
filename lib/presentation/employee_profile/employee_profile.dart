import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

const Color _primaryIconColor = Color(0xFFA13636);
const double _iconSize = 24.0;
const double _spacing = 16.0;

// --- Cấu hình dữ liệu menu ---
class _ProfileMenu {
  const _ProfileMenu({
    required this.title,
    required this.iconPath,
    required this.route,
  });

  final String title;
  final String iconPath;
  final String route;
}

// --- Trang chính ---
class EmployeeProfilePage extends StatefulWidget {
  const EmployeeProfilePage({super.key});

  static final List<_ProfileMenu> _menus = [
    _ProfileMenu(
      title: 'Báo cáo tổng hợp',
      iconPath: Assets.images.icons.icSummaryInformation.path,
      route: Routes.summaryInformation,
    ),
    _ProfileMenu(
      title: 'Mô tả công việc',
      iconPath: Assets.images.icons.icJobDescription.path,
      route: Routes.jobDescription,
    ),
    _ProfileMenu(
      title: 'Lịch sử làm việc',
      iconPath: Assets.images.icons.icWorkHistory.path,
      route: Routes.workHistory,
    ),
    _ProfileMenu(
      title: 'Lịch sử vi phạm',
      iconPath: Assets.images.icons.icViolationProcess.path,
      route: Routes.violationProcess,
    ),
    _ProfileMenu(
      title: 'Lịch sử khen thưởng',
      iconPath: Assets.images.icons.icHotro.path,
      route: Routes.commendationProcess,
    ),
    _ProfileMenu(
      title: 'Quá trình đánh giá năng lực',
      iconPath: Assets.images.icons.icWorkEfficiency.path,
      route: Routes.workEfficiency,
    ),
  ];

  @override
  State<EmployeeProfilePage> createState() => _EmployeeProfilePageState();
}

class _EmployeeProfilePageState extends State<EmployeeProfilePage> {
  late final int employeeId;
  late final EmployeeProfileController _controller = Get.put(EmployeeProfileController());

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is int) {
      employeeId = args;
    } else if (args is Map) {
      employeeId = int.tryParse('${args['employeeId'] ?? args['employee_id'] ?? 0}') ?? 0;
    } else {
      employeeId = 0;
    }
  }
  @override
  Widget build(BuildContext context) {
    final int myEmployeeId = _controller.userRepository.userId; // id của mình
    final bool isMe = employeeId == myEmployeeId;
    final bool canViewExtractProfile = _controller.userRepository.roleViewExtractProfile;
    final bool canView = isMe || canViewExtractProfile;

    final menus = [
      ...EmployeeProfilePage._menus,
      if (canView)
        _ProfileMenu(
          title: 'Lý lịch trích xuất',
          iconPath: Assets.images.icons.icExtractedProfile.path,
          route: Routes.extractionProfile,
        ),
      // if (_controller.userRepository.roleGroupViewPayroll)
        _ProfileMenu(
          title: 'Bảng lương theo ngày',
          iconPath: Assets.images.icons.icDailyWave.path,
          route: Routes.dailySalary,
        ),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: const CustomAppBar('Thông tin nhân viên'),
      body: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: menus.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _MenuTile(config: menus[index]),
        )
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.config});
  final _ProfileMenu config;

  void _navigateTo(String route) {
    final dynamic args = Get.arguments;

    int employeeId = 0;

    if (args is int) {
      employeeId = args;
    } else if (args is Map) {
      employeeId = int.tryParse('${args['employeeId'] ?? args['employee_id'] ?? 0}') ?? 0;
    }

    Get.toNamed(
      route,
      arguments: {'employeeId': employeeId},
    )?.catchError((e) {
      debugPrint('Navigation error to $route: $e');
    });
  }


  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        _navigateTo(config.route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: _spacing),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: SizedBox(
                width: _iconSize,
                height: _iconSize,
                child: SvgPicture.asset(
                  config.iconPath,
                  width: _iconSize,
                  height: _iconSize,
                  colorFilter: const ColorFilter.mode(
                    _primaryIconColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(width: _spacing),
            Expanded(
              child: Text(
                config.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}
