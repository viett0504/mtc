import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/core/models/work_management/views/job_dialog.dart';
import 'package:base_getx/presentation/parent_organization/widgets/no_permission_dialog.dart';
import 'package:base_getx/presentation/parent_organization/widgets/tree_line_painter.dart';
import 'package:base_getx/presentation/parent_organization/widgets/tree_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Widget buildAvatar(Color color, String initial, {required int size}) {
  return Container(
    width: size.toDouble(),
    height: size.toDouble(),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          color.withValues(alpha: 0.85),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.25),
          blurRadius: 6,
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
          letterSpacing: 0.5,
        ),
      ),
    ),
  );
}

Widget buildChildItem(GraphData child, bool isLast, EmployeeTreeView widget, BuildContext context) {
  final childCount = child.totalSubordinates?.toInt() ?? 0;
  bool hasChildren = !(child.isPeer ?? false);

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
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (widget.onEmployeeTap != null) {
                  widget.onEmployeeTap!(child.id, childCount, !hasChildren, child.name);
                }
              },
              // onLongPress: () {
              //   if (hasChildren) {
              //     widget.controller.getJobDescriptionParent(child.id).then(
              //           (data) => {
              //         if (context.mounted)
              //           showJobDescriptionPopup(
              //             context: context,
              //             title: 'Mô tả công việc',
              //             subtitle: child.name,
              //             descriptions: data,
              //             onPress: () {
              //               Get.back();
              //               ProjectTaskRequestModel model = ProjectTaskRequestModel(
              //                 namePersonal: child.name,
              //                 followWork: FollowWork.fromOtherUserWorkflow,
              //                 employeeId: child.id,
              //               );
              //               Get.toNamed(Routes.myWorkManagement, arguments: model);
              //             },
              //             idUser: child.id,
              //           ),
              //       },
              //     );
              //
              //   } else {
              //     showNoPermissionDialog(
              //       context,
              //       message: 'Bạn không có quyền xem dữ liệu này!',
              //       confirmText: 'Xác nhận',
              //       onConfirm: () {},
              //     );
              //   }
              // },
              borderRadius: BorderRadius.circular(12),
              splashColor:
              hasChildren ? AppColors.primary.withValues(alpha: 0.08) : AppColors.grayButton.withValues(alpha: 0.5),
              highlightColor:
              hasChildren ? AppColors.primary.withValues(alpha: 0.04) : AppColors.grayButton.withValues(alpha: 0.3),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasChildren ? AppColors.primary.withValues(alpha: 0.3) : AppColors.border,
                    width: hasChildren ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: hasChildren
                          ? AppColors.primary.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        if (hasChildren) {
                          Get.toNamed(
                            "/employeeProfilePage",
                            arguments: {'employeeId': child.id},
                          );
                        }
                      },

                      child: buildAvatar(
                        child.getAvatarColor(),
                        child.getInitial(),
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            child.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                              letterSpacing: 0.1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            child.jobTitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grayText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // if (childCount > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: hasChildren ? AppColors.primary.withValues(alpha: 0.1) : AppColors.grayButton,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$childCount',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: hasChildren ? AppColors.primary : AppColors.gray,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // ],
                        Icon(
                          Icons.chevron_right_rounded,
                          color: hasChildren ? AppColors.primary : AppColors.gray.withValues(alpha: 0.4),
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
