import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/in_out/in_out_controller.dart';
import 'package:base_getx/presentation/in_out/hour_edit/list_item.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_dialog_date_timer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class InOutHistoryPage2 extends StatefulWidget {
  const InOutHistoryPage2({super.key});

  @override
  State<InOutHistoryPage2> createState() => _InOutHistoryPage2State();
}

class _InOutHistoryPage2State extends State<InOutHistoryPage2> with AutomaticKeepAliveClientMixin {
  late InOutController _controller;

  String _formatDateTime(DateTime date) {
    return date.dayMonthYear();
  }

  Widget _buildDateTimeRangeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Obx(() {
        final hasRange = _controller.endDate != null;

        return InkWell(
          onTap: () async {
            final result = await CustomDialogDateTimer.showDateRangePickerDialog(
              context,
              title: 'Chọn khung thời gian',
              initialStartDate: _controller.startDate,
              initialEndDate: _controller.endDate,
            );

            if (result != null) {
              _controller.setStartDate(result.startDate);
              _controller.setEndDate(result.endDate);
              _controller.getInOutList(isRefresh: true);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.date_range_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: hasRange
                      ? Text(
                          '${_formatDateTime(_controller.startDate)} - ${_formatDateTime(_controller.endDate)}',
                          style: TextStyles.caption.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : Text(
                          'Chọn khung thời gian',
                          style: TextStyles.caption.copyWith(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                hasRange
                    ? InkWell(
                        onTap: () {
                          _controller.setStartDate(null);
                          _controller.setEndDate(null);
                          _controller.getInOutList(isRefresh: true);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.clear, size: 14, color: Colors.grey.shade700),
                        ),
                      )
                    : Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey.shade600),
              ],
            ),
          ),
        );
      }),
    );
  }

  @override
  void initState() {
    _controller = InOutController();
    if (Get.isRegistered<InOutController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getInOutList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: const CustomAppBar('Sửa giờ vào – ra'),
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SizedBox(height: 8),
          _buildDateTimeRangeSelector(),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(
              () => SmartRefresher(
                controller: _controller.hourListController,
                header: const WaterDropHeader(),
                footer: const ClassicFooter(),
                enablePullUp: true,
                onLoading: () {
                  _controller.getInOutList();
                },
                onRefresh: () {
                  _controller.getInOutList(isRefresh: true);
                },
                child: ListView.builder(
                  itemCount: _controller.listInOut.length,
                  itemBuilder: (_, index) {
                    final inOut = _controller.listInOut[index];
                    return InOutItem(
                      inOut: inOut,
                      onTapCheckIn: () {
                        Get.toNamed(
                          Routes.editInOutPage,
                          arguments: {
                            "inOut": inOut,
                            "typeCheckInOut": 'check_in',
                          },
                        );
                      },
                      onTapCheckOut: () {
                        Get.toNamed(
                          Routes.editInOutPage,
                          arguments: {
                            "inOut": inOut,
                            "typeCheckInOut": 'check_out',
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
