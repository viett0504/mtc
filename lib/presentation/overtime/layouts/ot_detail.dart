import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:base_getx/presentation/overtime/controller.dart';
import 'package:base_getx/presentation/overtime/layouts/widget/timeline.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

class OTDetailPage extends StatefulWidget {
  final OverTime overTime;
  final bool isMyRequest;

  const OTDetailPage({
    super.key,
    required this.overTime,
    required this.isMyRequest,
  });

  @override
  State<OTDetailPage> createState() => _OTDetailPageState();
}

class _OTDetailPageState extends State<OTDetailPage> {
  final controller = OvertimeController.call;

  @override
  void initState() {
    super.initState();
    controller.getOvertimeDetail(widget.overTime.id);
  }

  @override
  void dispose() {
    super.dispose();
    controller.disposeDetail();
  }

  Widget _buildWrapContent({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(10),
        child: child,
      );

  Widget buildContent({String? title, String? subTitle}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title ?? '', style: TextStyles.caption),
          Text(
            subTitle ?? '',
            style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      );

  Widget buildApprove({
    String? title,
    String? subTitle,
    RequestApprovalUser? requestApprovalUser,
  }) =>
      Container(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title ?? '', style: TextStyles.caption),
                Text(
                  subTitle ?? '',
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Container(
              child: _buildStatusManager(requestApprovalUser!),
            ),
          ],
        ),
      );

  Widget _buildStatus() {
    final status = OTStatus.fromString(widget.overTime.otStatus.key);
    Color background = switch (status) {
      OTStatus.confirm => const Color(0xFFFFE599),
      // OTStatus.draft => const Color(0xFFB8C8FF),
      OTStatus.done => const Color(0xFFB0E799),
      OTStatus.validate => const Color(0xFFB0E799),
      OTStatus.refuse => const Color(0xFFFEECEB),
      OTStatus.cancel => const Color(0xFFFEECEB),
      _ => AppColors.background
    };
    Color textColor = switch (status) {
      OTStatus.confirm => const Color(0xFFDEA500),
      // OTStatus.draft => const Color(0xFF2D5EFF),
      OTStatus.done => const Color(0xFF38761D),
      OTStatus.validate => const Color(0xFF38761D),
      OTStatus.refuse => const Color(0xFFF04438),
      OTStatus.cancel => const Color(0xFFF04438),
      _ => AppColors.background
    };
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        widget.overTime.otStatus.title,
        style: TextStyles.title.copyWith(
          color: textColor,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildStatusManager(RequestApprovalUser user) {
    OTManagerStatus? status = OTManagerStatus.values.firstWhereOrNull(
      (e) => e.key == user.state,
    );
    // Màu nền theo trạng thái
    Color background = switch (status) {
      // OTManagerStatus.confirm => const Color(0xFFFFE599),
      // OTManagerStatus.validate => const Color(0xFFB0E799),
      OTManagerStatus.approved => const Color(0xFFB0E799),
      OTManagerStatus.pending => const Color(0xFFFFE599),
      OTManagerStatus.refuse => const Color(0xFFFEECEB),
      OTManagerStatus.cancel => const Color(0xFFFEECEB),
      _ => AppColors.background
    };

// Màu chữ theo trạng thái đơn chính
    Color textColor = switch (status) {
      // OTManagerStatus.confirm => const Color(0xFFDEA500),
      // BusinessManagerType.done => const Color(0xFF38761D),
      // OTManagerStatus.validate => const Color(0xFF38761D),
      OTManagerStatus.approved => const Color(0xFF38761D),
      OTManagerStatus.pending => const Color(0xFFDEA500),
      OTManagerStatus.refuse => const Color(0xFFF04438),
      OTManagerStatus.cancel => const Color(0xFFF04438),
      _ => AppColors.background
    };
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        status?.title ?? '',
        style: TextStyles.title.copyWith(
          color: textColor,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Obx(
        () {
          return ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.all(0),
            itemBuilder: (context, index) {
              final message = controller.otDetail?.messageIds?[index];
              return Container(
                margin: const EdgeInsets.only(left: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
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
                          Text(
                            message?.authorId?.name ?? '',
                            style: TextStyles.caption,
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
                          Text(
                            (message?.date ?? DateTime.now()).fullDateTimeHourFirst(),
                            style: TextStyles.caption.copyWith(
                              color: const Color(0xFF8A8A8A),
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
            itemCount: controller.otDetail?.messageIds?.length ?? 0,
          );
        },
      ),
    );
  }

  Widget? _buildBottomButton(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: widget.isMyRequest
          ? InkWell(
              onTap: () {
                CustomDialog.showInputDialog(
                  context,
                  title: 'Lý do huỷ',
                  hint: 'Nhập lý do huỷ',
                  canEmpty: false,
                  negativeAction: () => Navigator.pop(context),
                  positiveAction: (reason) async {
                    final result = await controller.cancelOT(reason);
                    if (result) {
                      Get.back(result: true);
                      CustomSnackbar.showCustomSnackBar(
                        context,
                        'Đơn OT đã bị huỷ!',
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
                  'Huỷ đơn',
                  textAlign: TextAlign.center,
                  style: TextStyles.caption.copyWith(color: AppColors.redError),
                ),
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await CustomDialog.showInputDialog<bool>(
                        context,
                        title: 'Lý do từ chối',
                        hint: 'Nhập lý do từ chối',
                        negativeAction: () => Get.back(),
                        positiveAction: (reason) async {
                          final result = await controller.refuseOT(reason);
                          if (result) {
                            Get.back(result: true);
                            CustomSnackbar.showCustomSnackBar(
                              context,
                              'Đơn OT đã bị từ chối!',
                              SnackbarType.success,
                            );
                          }
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: const Text('Từ chối'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      final result = await controller.approveOT();
                      if (result) {
                        Get.back(result: true);
                        CustomSnackbar.showCustomSnackBar(
                          context,
                          'Đơn OT đã được duyệt!',
                          SnackbarType.success,
                        );
                      }
                    },
                    child: const Text('Duyệt'),
                  ),
                ),
              ],
            ),
    );
  }

  String formatHourMinute(double hour) {
    int h = hour.toInt();
    int m = ((hour - h) * 60).round();
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        'Chi tiết đơn OT',
        actions: [],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildWrapContent(
                child: Obx(
                  () => buildContent(
                    title: 'Tiêu đề',
                    subTitle: controller.otDetail?.title,
                  ),
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              _buildWrapContent(
                child: Obx(
                  () => buildContent(
                    title: 'Nhân viên đăng ký OT',
                    subTitle: controller.otDetail?.employeeId?.name ?? '',
                  ),
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              _buildWrapContent(
                child: Obx(() {
                  return buildContent(
                    title: 'Loại OT',
                    subTitle: controller.otDetail?.overtimePlanIds?.firstOrNull?.overtimeTypeId?.name ?? "",
                  );
                }),
              ),
              const SizedBox(
                height: 8,
              ),
              _buildWrapContent(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Ngày OT', style: TextStyles.caption),
                    Obx(() {
                      final plans = controller.otDetail?.overtimePlanIds;
                      final planDate =
                          (plans != null && plans.isNotEmpty) ? plans.first.date.toString().fromDateString() : '';

                      return Text(
                        planDate,
                        style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildWrapContent(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Từ', style: TextStyles.caption),
                          Obx(
                            () {
                              final time = controller.otDetail?.overtimePlanIds?.firstOrNull?.timeStart;
                              return Text(
                                formatHourMinute(time ?? 0),
                                style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildWrapContent(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Đến', style: TextStyles.caption),
                          Obx(
                            () {
                              final time = controller.otDetail?.overtimePlanIds?.firstOrNull?.timeEnd;
                              return Text(
                                formatHourMinute(time ?? 0),
                                style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildWrapContent(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Giờ làm theo kế hoạch',
                            style: TextStyles.caption,
                          ),
                          Obx(
                            () {
                              final timeStart = controller.otDetail?.overtimePlanIds?.firstOrNull?.timeStart;
                              final timeEnd = controller.otDetail?.overtimePlanIds?.firstOrNull?.timeEnd;
                              return Text(
                                '${((timeEnd ?? 0) - (timeStart ?? 0)).toStringAsFixed(1)}h',
                                style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildWrapContent(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Trạng thái', style: TextStyles.caption),
                          _buildStatus(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Obx(
                () => Column(
                  children: (controller.otDetail?.requestApprovalUserLineIds ?? []).asMap().entries.map((entry) {
                    final isLast = entry.key == (controller.otDetail!.requestApprovalUserLineIds!.length - 1);
                    return Column(
                      children: [
                        _buildWrapContent(
                          child: SizedBox(
                            width: double.infinity,
                            child: buildApprove(
                              title: 'Phê duyệt cấp ${entry.key + 1}',
                              subTitle: entry.value.userId?.name ?? '---',
                              requestApprovalUser: entry.value,
                            ),
                          ),
                        ),
                        if (!isLast) const SizedBox(height: 12),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              _buildWrapContent(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Số giờ thực tế', style: TextStyles.caption),
                      Obx(() {
                        final planText = controller.otDetail?.overtimePlanIds
                                ?.map((e) => e.actualHours?.toStringAsFixed(2)) // hoặc chỉ cần e nếu là List<String>
                                .join('\n ') ??
                            '---';
                        return Text(
                          '$planText h',
                          style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildWrapContent(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.otDetail?.type == BusinessType.refuse ? 'Lý do từ chối' : 'Lý do OT',
                        style: TextStyles.caption,
                      ),
                      Obx(
                        () {
                          final reasonReject = controller.otDetail?.requestApprovalUserLineIds?.isNotEmpty == true
                              ? controller.otDetail!.requestApprovalUserLineIds?.first.reason
                              : null;
                          String? reasonName = controller.otDetail?.type == BusinessType.refuse
                              ? reasonReject
                              : controller.otDetail?.description;

                          return Text(
                            reasonName ?? '',
                            style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () {
                  return controller.otDetail?.state != OTStatus.cancel.key
                      ? Container()
                      : Column(
                          children: [
                            _buildWrapContent(
                              child: SizedBox(
                                width: double.infinity,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Lý do huỷ',
                                      style: TextStyles.caption,
                                    ),
                                    Text(
                                      controller.otDetail?.reasonCancel ?? '',
                                      style: TextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        );
                },
              ),
              _buildWrapContent(
                child: Obx(
                  () {
                    return ListView.builder(
                      reverse: true,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(0),
                      itemBuilder: (context, index) {
                        final message = controller.otDetail?.messageIds?[index];
                        return Container(
                          margin: const EdgeInsets.only(left: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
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
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(left: 8.0),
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
                                      Padding(
                                        padding: const EdgeInsets.only(left: 8.0),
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
                              ),
                            ],
                          ),
                        );
                      },
                      itemCount: controller.otDetail?.messageIds?.length ?? 0,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Obx(() {
        if (controller.otDetail == null) {
          return const SizedBox();
        }
        return Visibility(
          visible: controller.isVisibleBottomButton,
          child: _buildBottomButton(context) ?? const SizedBox(),
        );
      }),
    );
  }
}
