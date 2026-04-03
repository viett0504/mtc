import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/presentation/leave_request/widget/leave_request_header.dart';
import 'package:base_getx/presentation/leave_request/widget/leave_request_item.dart';
import 'package:base_getx/presentation/leave_request/widget/leave_request_summary.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/extensions/widget_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class LeaveRequestList extends StatelessWidget {
  final LeaveRequestController controller;
  final bool isMyRequest;

  const LeaveRequestList({
    super.key,
    required this.controller,
    required this.isMyRequest,
  });

  // Text constants
  static const String _kRefreshComplete = '';
  static const String _kFooterIdle = '';
  static const String _kFooterNoData = '';
  static const String _kFooterCanLoading = '';
  static const String _kFooterLoading = '';
  static const String _kFooterFailed = '';

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SmartRefresher(
        controller: controller.leaveListController,
        enablePullUp: true,
        header: const WaterDropHeader(
          complete: Text(_kRefreshComplete),
          completeDuration: Duration(milliseconds: 1),
        ),
        footer: const ClassicFooter(
          idleText: _kFooterIdle,
          noDataText: _kFooterNoData,
          canLoadingText: _kFooterCanLoading,
          loadingText: _kFooterLoading,
          failedText: _kFooterFailed,
        ),
        onRefresh: () => controller.getLeaveList(isMyRequest, isRefresh: true),
        onLoading: () => controller.getLeaveList(isMyRequest),
        child: CustomScrollView(
          slivers: [
            // Header Section
            SliverPadding(
              padding: const EdgeInsets.only(top: 12),
              sliver: SliverToBoxAdapter(
                child: LeaveRequestHeader(
                  controller: controller,
                  isMyRequest: isMyRequest,
                ),
              ),
            ),

            // Divider
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              sliver: SliverToBoxAdapter(
                child: Divider(
                  height: 1,
                  color: AppColors.gray.withValues(alpha: 0.3),
                ),
              ),
            ),

            // Summary Section (1/3 màn hình)
            SliverToBoxAdapter(
              child: SizedBox(
                // height: summaryHeight,
                child: LeaveRequestSummary(controller: controller),
              ),
            ),

            // List Items
            SliverPadding(
              padding: const EdgeInsets.only(top: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => LeaveRequestItem(
                    leave: controller.leaveDate[index],
                    isMyRequest: isMyRequest,
                    onTap: () => _handleItemTap(controller.leaveDate[index]),
                  ),
                  childCount: controller.leaveDate.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleItemTap(dynamic leave) {
    Get.toNamed(
      Routes.leaveRequestDetail,
      arguments: {
        "leave": leave,
        "isMyRequest": isMyRequest,
      },
    )?.then((value) {
      if (value == true) {
        controller.getLeaveList(isMyRequest, isRefresh: true);
      }
    });
  }
}

