import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

class LeaveRequestDetailPage extends StatefulWidget {
  final Leave leave;
  final bool isMyRequest;

  const LeaveRequestDetailPage({
    super.key,
    required this.leave,
    this.isMyRequest = true,
  });

  @override
  State<LeaveRequestDetailPage> createState() => _LeaveRequestDetailPageState();
}

class _LeaveRequestDetailPageState extends State<LeaveRequestDetailPage> {
  final controller = LeaveRequestController.call;

  @override
  void initState() {
    super.initState();
    controller.getLeaveDetail(widget.leave.id);
  }

  @override
  void dispose() {
    super.dispose();
    controller.disposeDetail();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        AppStrings.detailLeaveRequest,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    Obx(
                      () => _buildType(
                        title: AppStrings.typeLeave,
                        subTitle: controller.leaveDetail?.holidayStatusId?.name ?? '',
                      ),
                    ),
                    _buildDate(),
                    _buildStatus(),
                    Obx(
                      () => _buildType(
                        title: AppStrings.personalApprove,
                        subTitle: (controller.leaveDetail?.approverIds ?? [])
                            .map((e) => e.userId?.name ?? '')
                            .where((name) => name.isNotEmpty)
                            .join('\n'),
                      ),
                    ),
                    _buildReason(),
                    _buildRejectReason(),
                    _buildCancelReason(),
                    _buildTimeline(),
                  ],
                ),
              ),
            ),
          ),
          Obx(() {
            if (controller.leaveDetail == null) {
              return const SizedBox();
            }
            return Visibility(
              visible: controller.isVisibleBottomButton,
              child: _buildBottomBtn(context),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRejectReason() {
    return Obx(
      () {
        return controller.leaveDetail?.stateList != LeaveState.refuse
            ? Container()
            : Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.reasonForReject,
                      style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                    ),
                    Text(
                      controller.refuseReason.value,
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFF04438),
                      ),
                    ),
                  ],
                ),
              );
      },
    );
  }

  Widget _buildCancelReason() {
    return Obx(
      () {
        return controller.leaveDetail?.stateList != LeaveState.cancel
            ? Container()
            : Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.reasonForCancel,
                      style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                    ),
                    Text(
                      controller.leaveDetail?.reason ?? '',
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFF04438),
                      ),
                    ),
                  ],
                ),
              );
      },
    );
  }

  Widget _buildReason() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.reasonForLeave,
            style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
          ),
          Obx(
            () {
              return Text(
                controller.leaveDetail?.name ?? '',
                style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatus() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.timeOff,
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(
                  () {
                    return Text(
                      controller.durationTime.value ?? '',
                      style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(
          width: 8,
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.status,
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(
                  () {
                    final state = controller.leaveDetail?.stateList;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: state == LeaveState.validate
                            ? const Color(0xFFB0E799)
                            : state == LeaveState.refuse || state == LeaveState.cancel
                                ? const Color(0xFFFEECEB)
                                : const Color(0xFFFFE599),
                      ),
                      child: Text(
                        state?.title ?? '',
                        style: TextStyles.caption.copyWith(
                          color: state == LeaveState.validate
                              ? const Color(0xFF38761D)
                              : state == LeaveState.refuse || state == LeaveState.cancel
                                  ? const Color(0xFFF04438)
                                  : const Color(0xFFDEA500),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDate() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.from,
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(
                  () {
                    return Text(
                      controller.leaveDetail?.dateFrom?.fullDateTimeSlash() ?? '',
                      style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(
          width: 8,
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.to,
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(
                  () {
                    return Text(
                      controller.leaveDetail?.dateTo?.fullDateTimeSlash() ?? '',
                      style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildType({String? title, String? subTitle}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Text(
              title ?? AppStrings.typeLeave,
              style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
            ),
          ),
          Expanded(
            child: Text(
              subTitle ?? '',
              style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 10,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Obx(
        () {
          return ListView.builder(
            reverse: true,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.all(0),
            itemBuilder: (context, index) {
              final message = controller.leaveDetail?.messageIds?[index];
              return Container(
                margin: const EdgeInsets.only(left: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(left: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          AppConstants.baseImageUrl + (message?.avatar ?? ''),
                          width: 32,
                          height: 32,
                          fit: BoxFit.fill,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const SizedBox(
                              width: 32,
                              height: 32,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 32,
                              height: 32,
                              color: AppColors.greenCheck,
                              child: Center(
                                child: Text(
                                  message?.authorId?.name?.substring(0, 1) ?? '',
                                  style: TextStyles.heading2.copyWith(
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              message?.authorId?.name ?? '',
                              style: TextStyles.caption,
                            ),
                          ),
                          Html(
                            data: message?.body ?? '',
                            style: {
                              'p': Style.fromTextStyle(
                                TextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            },
                          ),
                          const SizedBox(
                            height: 4,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              (message?.date ?? DateTime.now()).fullDateTimeHourFirst(),
                              style: TextStyles.caption.copyWith(
                                color: const Color(0xFF8A8A8A),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            itemCount: controller.leaveDetail?.messageIds?.length ?? 0,
          );
        },
      ),
    );
  }

  Widget _buildBottomBtn(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 1,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: widget.isMyRequest
          ? InkWell(
              onTap: () async {
                final result = await controller.deleteLeave();
                if (result) {
                  Get.back(result: true);
                  CustomSnackbar.showCustomSnackBar(
                    context,
                    'Đơn đã xóa!',
                    SnackbarType.success,
                  );
                }
                // CustomDialog.showInputDialog(
                //   context,
                //   title: AppStrings.reasonForLeave,
                //   hint: AppStrings.enterReasonForLeave,
                //   canEmpty: false,
                //   positiveAction: (reason) async {
                //     final result = await controller.deleteLeave();
                //     if (result) {
                //       Get.back(result: true);
                //       CustomSnackbar.showCustomSnackBar(
                //         context,
                //         'Đơn nghỉ đã bị huỷ!',
                //         SnackbarType.success,
                //       );
                //     }
                //   },
                // );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.redError,
                  ),
                ),
                child: Text(
                  'Xóa đơn',
                  textAlign: TextAlign.center,
                  style: TextStyles.caption.copyWith(color: AppColors.redError),
                ),
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      CustomDialog.showInputDialog(
                        context,
                        title: AppStrings.reasonForReject,
                        hint: AppStrings.enterReasonForReject,
                        canEmpty: false,
                        negativeAction: () => Navigator.pop(context),
                        positiveAction: (reason) async {
                          Navigator.pop(context);
                          final result = await controller.refuseLeave(reason);
                          if (result) {
                            Get.back(result: true);
                            CustomSnackbar.showCustomSnackBar(
                              context,
                              'Đơn nghỉ đã bị từ chối!',
                              SnackbarType.success,
                            );
                          }
                        },
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.redError,
                        ),
                      ),
                      child: Text(
                        AppStrings.reject,
                        textAlign: TextAlign.center,
                        style: TextStyles.caption.copyWith(color: AppColors.redError),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 16,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final result = await controller.approveLeave();
                      if (result) {
                        Get.back(result: true);
                        CustomSnackbar.showCustomSnackBar(
                          context,
                          'Đơn nghỉ đã được duyệt!',
                          SnackbarType.success,
                        );
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        AppStrings.approve,
                        textAlign: TextAlign.center,
                        style: TextStyles.caption.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
