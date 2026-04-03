import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/core/models/work_management/views/job_dialog.dart';
import 'package:base_getx/presentation/organization/widgets/tree_widget.dart';
import 'package:base_getx/presentation/parent_organization/widgets/tree_line_painter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Widget buildAvatar(
    Color color,
    String initial, {
      required int size,
      VoidCallback? onTap,
    }) {
  final avatar = Container(
    width: size.toDouble(),
    height: size.toDouble(),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, color.withValues(alpha: 0.8)],
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.3),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Center(
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: (size / 2.8).toDouble(),
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  if (onTap == null) return avatar;

  return Material(
    color: Colors.transparent,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: avatar,
    ),
  );
}


Widget buildChildItem(GraphData child, bool isLast, EmployeeTreeView widget, BuildContext context) {
  final childCount = child.totalSubordinates?.toInt() ?? 0;
  final hasChildren = childCount > 0;

  bool childIsPeer = !(child.isPeer ?? false);

  // Định nghĩa màu sắc cho từng trạng thái
  final cardColor = hasChildren
      ? const Color(0xFFF0F9FF) // Light blue background cho clickable
      : const Color(0xFFFAFAFA); // Gray background cho non-clickable

  final borderColor = hasChildren
      ? AppColors.primary.withValues(alpha: 0.3) // Border như cũ cho clickable
      : const Color(0xFFE5E7EB); // Gray border cho non-clickable

  final iconColor = hasChildren
      ? AppColors.primary // Blue icon
      : const Color(0xFF9CA3AF); // Gray icon

  final badgeColor = hasChildren
      ? AppColors.primary // Blue badge
      : const Color(0xFF6B7280); // Gray badge

  final badgeBackground = hasChildren
      ? AppColors.primary.withValues(alpha: 0.1) // Light blue badge background
      : const Color(0xFFF3F4F6); // Light gray badge background

  return IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 48,
          child: CustomPaint(
            painter: TreeLinePainter(
              isLast: isLast,
              color: AppColors.grayText,
            ),
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: hasChildren ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: hasChildren
                      ? const Color.fromARGB(255, 255, 174, 174).withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.04),
                  blurRadius: hasChildren ? 12 : 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                buildAvatar(
                    hasChildren ? child.getAvatarColor() : const Color(0xFF9CA3AF),
                    child.getInitial(),
                    size: 36,
                    onTap: () {
                      if(childIsPeer) {
                        Get.toNamed(Routes.employeeProfilePage,
                            arguments: child.id);
                      }
                    }
                ),

                const SizedBox(width: 12),

                // ✅ Phần còn lại: vẫn click để mở cây / báo không có cấp dưới
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        widget.onEmployeeTap?.call(child.id, childCount, hasChildren, child.name, childIsPeer);
                      },
                      // onLongPress: () {
                      //   widget.controller.getJobDescription(child.id).then((data) {
                      //     if (context.mounted) {
                      //       showJobDescriptionPopup(
                      //         context: context,
                      //         title: 'Mô tả công việc',
                      //         subtitle: child.name,
                      //         descriptions: data,
                      //         onPress: () {
                      //           Get.back();
                      //           final model = ProjectTaskRequestModel(
                      //             namePersonal: child.name,
                      //             followWork: FollowWork.fromOtherUserWorkflow,
                      //             employeeId: child.id,
                      //           );
                      //           Get.toNamed(Routes.myWorkManagement, arguments: model);
                      //         },
                      //         idUser: child.id,
                      //       );
                      //     }
                      //   });
                      // },
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  child.name,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: hasChildren ? const Color(0xFF1F2937) : const Color(0xFF6B7280),
                                    letterSpacing: 0.1,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  child.jobTitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: hasChildren ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: badgeBackground,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: badgeColor.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              '$childCount',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: badgeColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: hasChildren ? iconColor.withValues(alpha: 0.1) : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              hasChildren ? Icons.arrow_forward_ios_rounded : Icons.lock_outline_rounded,
                              color: iconColor,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

      ],
    ),
  );
}

Widget buildEmptyState() {
  return Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          Text(
            'Không có dữ liệu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sơ đồ tổ chức hiện không có dữ liệu để hiển thị',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    ),
  );
}
