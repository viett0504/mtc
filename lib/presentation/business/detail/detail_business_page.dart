import 'dart:io';
import 'package:intl/intl.dart';

import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/common/widget/common_base64_viewer.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/presentation/business/controller.dart';
import 'package:base_getx/presentation/business/detail/widget/timeline.dart';
import 'package:base_getx/presentation/payment_request/widgets/file_box.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';

class BusinessDetailPage extends StatefulWidget {
  final BusinessModel business;
  final bool isMyRequest;
  final bool isWorkFromHome;

  const BusinessDetailPage({
    super.key,
    required this.business,
    required this.isMyRequest,
    required this.isWorkFromHome,
  });

  @override
  State<BusinessDetailPage> createState() => _BusinessDetailPageState();
}

class _BusinessDetailPageState extends State<BusinessDetailPage> {
  final controller = BusinessController.call;

  @override
  void initState() {
    super.initState();
    controller.getBusinessDetail(widget.business.id);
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
      appBar: CustomAppBar(
        widget.isWorkFromHome ? 'Chi tiết đơn làm việc tại nhà' : 'Chi tiết đơn công tác - đào tạo',
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    _buildType(),
                    _buildDate(),
                    _buildStatus(),
                    Obx(() {
                      final v = controller.businessDetail?.transport;
                      return _buildWidget(
                        title: 'Phương tiện',
                        subTitle: controller.businessDetail?.transport ?? '---',
                      );
                    }),
                    widget.isWorkFromHome
                        ? Obx(() {
                            final location = controller.businessDetail?.location;
                            return _buildWidget(
                              title: 'Loại tính công',
                              subTitle: location?.loaiTinhCong ?? '---',
                            );
                          })
                        : const SizedBox.shrink(),
                    Obx(() {
                      final approverList = controller.businessDetail?.approvers;
                      return _buildWidget(
                        title: 'Người duyệt',
                        subTitle: (approverList != null && approverList.isNotEmpty)
                            ? (approverList.first.user?.name ?? '---')
                            : '---',
                      );
                    }),
                    _buildReason(),
                    _buildRejectReason(),
                    Obx(
                      () => (controller.businessDetail?.attachments ?? []).isNotEmpty
                          ? Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Text(
                                    'File đính kèm',
                                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox(),
                    ),
                    Obx(
                      () => Column(
                        children: (controller.businessDetail?.attachments ?? []).map((file) {
                          return FileBox(
                            fileName: file.name ?? 'Unknown File',
                            fileSizeInBytes: file.fileSizeInBytes,
                            onTap: () async {
                              final path = await file.getTempFilePath(); // 👈 Chờ Future
                              if (path == null || !File(path).existsSync()) {
                                EasyLoading.showToast(
                                  'File không tồn tại',
                                  toastPosition: EasyLoadingToastPosition.center,
                                );
                                return;
                              }
                              Get.to(
                                () => CommonBase64Viewer(
                                  filePath: path,
                                  fileName: file.name ?? '',
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    Obx(
                      () => (controller.businessDetail?.messages ?? []).isNotEmpty
                          // ? Container(
                          //     padding: const EdgeInsets.all(16),
                          //     width: double.infinity,
                          //     decoration: BoxDecoration(
                          //       color: Colors.white,
                          //       borderRadius: BorderRadius.circular(12),
                          //     ),
                          //     child: TimelineWidget(
                          //       messages: controller.businessDetail?.messages ?? [],
                          //     ),
                          //   )
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: Colors.white,
                              ),
                              child: ListView.builder(
                                reverse: true,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                padding: const EdgeInsets.all(0),
                                itemBuilder: (context, index) {
                                  final message = controller.businessDetail?.messages?[index];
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
                                                      message?.author?.name?.substring(0, 1) ?? '',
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
                                                  message?.author?.name ?? '',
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
                                                  (message?.date ?? DateTime.now()).toString(),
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
                                itemCount: controller.businessDetail?.messages?.length ?? 0,
                              ),
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Obx(() {
            if (controller.businessDetail == null) {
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
        final reason = controller.businessDetail?.approvers
            ?.firstWhereOrNull(
              (e) => e.reason != null && e.reason!.trim().isNotEmpty,
            )
            ?.reason;
        return controller.businessDetail?.state == BusinessType.refuse.key
            ? Container(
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
                      'Lý do từ chối',
                      style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                    ),
                    Text(
                      reason ?? '',
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFF04438),
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox();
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
            widget.isWorkFromHome ? 'Lý do làm việc tại nhà' : 'Lý do công tác - đào tạo',
            style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
          ),
          Obx(
            () {
              return Text(
                controller.businessDetail?.description ?? '---',
                style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessType() {
    Color background = switch (controller.businessDetail?.type) {
      BusinessType.confirm => const Color(0xFFFFE599),
      // BusinessType.draft => const Color(0xFFB8C8FF),
      // BusinessType.done => const Color(0xFFB0E799),
      BusinessType.validate => const Color(0xFFB0E799),
      BusinessType.refuse => const Color(0xFFFEECEB),
      BusinessType.cancel => const Color(0xFFFEECEB),
      _ => AppColors.background
    };
    Color textColor = switch (controller.businessDetail?.type) {
      BusinessType.confirm => const Color(0xFFDEA500),
      // BusinessType.draft => const Color(0xFF2D5EFF),
      // BusinessType.done => const Color(0xFF38761D),
      BusinessType.validate => const Color(0xFF38761D),
      BusinessType.refuse => const Color(0xFFF04438),
      BusinessType.cancel => const Color(0xFFF04438),
      _ => AppColors.background
    };
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        controller.businessDetail?.type.title ?? '',
        style: TextStyles.title.copyWith(
          color: textColor,
          fontSize: 12,
        ),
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
                  'Địa điểm',
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(
                  () => Text(
                    controller.businessDetail?.locationPoint ?? '---',
                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                  ),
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
                  'Trạng thái',
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(() => _buildBusinessType()),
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
                  'Từ',
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(
                  () {
                    return Text(
                      controller.businessDetail?.dateFrom?.isNotEmpty == true
                          ? DateFormatterUtil.formatFull(
                                controller.businessDetail!.dateFrom,
                              ) ??
                              ''
                          : '',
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
                  'Đến',
                  style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
                ),
                Obx(
                  () {
                    return Text(
                      controller.businessDetail?.dateTo?.isNotEmpty == true
                          ? DateFormatterUtil.formatFull(
                                controller.businessDetail!.dateTo,
                              ) ??
                              ''
                          : '',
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

  Widget _buildType() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isWorkFromHome ? 'Loại làm việc tại nhà' : 'Loại công tác',
            style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
          ),
          Obx(
            () {
              return Text(
                controller.businessDetail?.businessTripType?.name ?? '',
                style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWidget({String? title, String? subTitle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title ?? 'Loại công tác',
            style: TextStyles.caption.copyWith(fontWeight: FontWeight.w300),
          ),
          Text(
            subTitle ?? 'Loại công tác',
            style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600),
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
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.all(0),
            itemBuilder: (context, index) {
              final message = controller.businessDetail?.messages?[index];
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
                                  message?.author?.name?.substring(0, 1) ?? '',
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
                            message?.author?.name ?? '',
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
                            message?.date ?? '',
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
            itemCount: controller.businessDetail?.messages?.length ?? 0,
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
      child: Obx(() {
        final detail = controller.businessDetailObs.value;

        if (widget.isMyRequest) {
          return InkWell(
            onTap: () async {
              final result = await controller.deleteBusiness();
              if (result) {
                Get.back(result: true);
                CustomSnackbar.showCustomSnackBar(
                  context,
                  'Đơn đã bị xóa!',
                  SnackbarType.success,
                );
              }
              // CustomDialog.showInputDialog(
              //   context,
              //   title: 'Lý do huỷ',
              //   hint: 'Nhập lý do huỷ',
              //   canEmpty: false,
              //   positiveAction: (reason) async {
              //     final result = await controller.cancelBusiness(reason);
              //     if (result) {
              //       Get.back(result: true);
              //       CustomSnackbar.showCustomSnackBar(
              //         context,
              //         'Đơn đã bị huỷ!',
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
                border: Border.all(color: AppColors.redError),
              ),
              child: Text(
                'Xóa đơn',
                textAlign: TextAlign.center,
                style: TextStyles.caption.copyWith(color: AppColors.redError),
              ),
            ),
          );
        }

        if (detail?.state == BusinessType.validate.key) {
          return Container();
        }

        return Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  CustomDialog.showInputDialog(
                    context,
                    title: 'Lý do từ chối',
                    hint: 'Nhập lý do từ chối',
                    canEmpty: false,
                    negativeAction: () => Get.back(),
                    positiveAction: (reason) async {
                      final result = await controller.refuseBusiness(reason);
                      if (result) {
                        CustomSnackbar.showCustomSnackBar(
                          context,
                          widget.isWorkFromHome ? 'Đơn bị từ chối' : 'Đơn công tác đã bị từ chối!',
                          SnackbarType.success,
                        );
                        Get.back();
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
                    border: Border.all(color: AppColors.redError),
                  ),
                  child: Text(
                    'Từ chối',
                    textAlign: TextAlign.center,
                    style: TextStyles.caption.copyWith(color: AppColors.redError),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () async {
                  final result = await controller.approveBusiness();
                  if (result) {
                    Get.back(result: true);
                    CustomSnackbar.showCustomSnackBar(
                      context,
                      widget.isWorkFromHome ? 'Đơn làm việc tại nhà đã được duyệt!' : 'Đơn công tác đã được duyệt!',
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
                    'Duyệt',
                    textAlign: TextAlign.center,
                    style: TextStyles.caption.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
