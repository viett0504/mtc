import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/presentation/work_management/detail_work_management/detail_my_work_controller.dart';
import 'package:base_getx/presentation/work_management/detail_work_management/view/assigned_user_scard.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/presentation/work_management/view/status_selector_content_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class DetailMyWorkManagement extends StatefulWidget {
  final ProjectTaskRequestModel? model;

  const DetailMyWorkManagement({super.key, this.model});

  @override
  State<DetailMyWorkManagement> createState() => _DetailMyWorkManagementState();
}

class _DetailMyWorkManagementState extends State<DetailMyWorkManagement> {
  late final DetailWorkController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DetailWorkController(requestModel: widget.model!);
    _controller.fetchDetailTask();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        'Chi tiết công việc',
        actions: [
          InkWell(
            onTap: () async {
              await Get.toNamed(
                Routes.createMyWorkPage,
                arguments: {
                  'model': ProjectTaskRequestModel(
                    taskId: _controller.detailTask.value?.id,
                    projectId: _controller.detailTask.value?.projectId ?? 0,
                    projectName: widget.model?.projectName ?? '',
                    systemRegistryId: widget.model?.systemRegistryId ?? 0,
                    status: widget.model?.status,
                  ),
                  'detail': _controller.detailTask.value,
                },
              )?.then((v) {
                _controller.fetchDetailTask();
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              child: SvgPicture.asset(Assets.images.icons.icEdit.path),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                roundedInfoRow('Tên công việc', _controller.detailTask.value?.name ?? '---'),
                roundedInfoRow('Dự án', widget.model?.projectName ?? '---'),
                SizedBox(
                    width: double.infinity,
                    child: AssignedUsersCard(
                      users: _controller.detailTask.value?.userIds ?? [],
                    )
                    // _infoTile(
                    //   'Người được phân công',
                    //   _controller.detailTask.value?.userIds
                    //           .map((e) => e.name)
                    //           .join('\n') ??
                    //       'Không có người được phân công',
                    // )
                    ),
                planDateRangeTile(DateFormatterUtil.formatFull(_controller.detailTask.value?.plannedDateBegin) ?? '---',
                    DateFormatterUtil.formatFull(_controller.detailTask.value?.plannedDateEnd) ?? '---'),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _infoTile('Mức độ ưu tiên', _controller.detailTask.value?.mucDo?.valueMucDo ?? '---'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _infoTile('Hạn chót', _controller.detailTask.value?.dateDeadline ?? '---'),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                    width: double.infinity,
                    child: statusTile('Trạng thái', _controller.detailTask.value?.stageId?.name ?? '---')),
                SizedBox(
                    width: double.infinity,
                    child: _infoDetailHtml('Yêu cầu công việc', _controller.detailTask.value?.description ?? '---')),
                const SizedBox(height: 20),
                const Column(
                  children: [
                    // TimelineItem(
                    //   dotColor: Color(0xFFD4A437),
                    //   title: 'Đơn đang được thực hiện',
                    //   subtitle:
                    //       'Người thực hiện: Phạm Minh Tú - Team Lead - Phòng công nghệ',
                    //   time: '20:46 28/10/2024',
                    //   isBold: true,
                    // ),
                    // TimelineItem(
                    //   dotColor: Colors.grey,
                    //   title: 'Đơn công việc đã được tạo',
                    //   subtitle:
                    //       'Người tạo: Phạm Minh Tú - Team Lead - Phòng công nghệ',
                    //   time: '20:45 28/10/2024',
                    //   isBold: true,
                    //   showLine: false,
                    // ),
                  ],
                ),
              ],
            )),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(0, -2),
              blurRadius: 6,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: ButtonWidget(
          title: 'Cập nhật trạng thái',
          isActive: true,
          onPress: () async {
            showStatusSelector(context,
                statuses: widget.model?.status ?? [], selected: _controller.selectedStatus.value, onConfirm: (status) {
              _controller.selectedStatus.value = status;
              _controller.updateTask().then((v) async {
                await _controller.fetchDetailTask();
              });
            });
          },
        ),
      ),
    );
  }

  Widget _infoTile(String title, String value, {Color? backgroundColor, Color? textColor}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyles.bodyText.copyWith(color: Colors.black)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyles.bodyText.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _infoDetailHtml(String title, String value, {Color? backgroundColor, Color? textColor}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyles.bodyText.copyWith(color: Colors.black)),
          const SizedBox(height: 4),
          Html(
            data: value.isNotEmpty ? value : "---",
            style: {
              "*": Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
                color: textColor ?? Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: FontSize(14),
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget statusTile(String label, String statusText) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyles.bodyText.copyWith(color: Colors.black)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEB9F),
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                Text(statusText, style: TextStyles.bodyText.copyWith(color: Colors.black, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget roundedInfoRow(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 4,
            child: Text(
              title,
              style: TextStyles.bodyText.copyWith(color: Colors.black),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: TextStyles.bodyText.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  Widget planDateRangeTile(String from, String to) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ngày theo kế hoạch',
            style: TextStyles.bodyText.copyWith(color: Colors.black),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  text: 'Từ: ',
                  style: TextStyles.bodyText.copyWith(color: Colors.black),
                  children: [
                    TextSpan(
                      text: from,
                      style: TextStyles.bodyText.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  text: 'Đến: ',
                  style: TextStyles.bodyText.copyWith(color: Colors.black),
                  children: [
                    TextSpan(
                      text: to,
                      style: TextStyles.bodyText.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _statusStep({required String label, required bool isActive}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFA13636) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFA13636)),
      ),
      child: Text(
        textAlign: TextAlign.center,
        label,
        style: TextStyle(
          color: isActive ? Colors.white : const Color(0xFFA13636),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

void showStatusSelector(
  BuildContext context, {
  required List<StatusModel> statuses,
  required StatusModel? selected,
  required ValueChanged<StatusModel> onConfirm,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) {
      return StatusSelectorContent(
        statuses: statuses,
        selected: selected,
        onConfirm: onConfirm,
      );
    },
  );
}
