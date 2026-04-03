import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/overtime/controller.dart';
import 'package:base_getx/presentation/overtime/widgets/item_overtime.dart';
import 'package:base_getx/presentation/overtime/widgets/status_dialog.dart';
import 'package:base_getx/presentation/overtime/widgets/status_manager_dialog.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_dialog_date_timer.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class OvertimePage extends StatefulWidget {
  final bool isMyRequest;
  const OvertimePage({super.key, this.isMyRequest = true});

  @override
  State<OvertimePage> createState() => _OvertimePageState();
}

class _OvertimePageState extends State<OvertimePage> {
  late final OvertimeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(OvertimeController());

    // Thiết lập khoảng mặc định: 7 ngày trước → 7 ngày sau
    _controller.setStartDate(DateTime.now().subtract(const Duration(days: 7)));
    _controller.setEndDate(DateTime.now().add(const Duration(days: 7)));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.getListOT(widget.isMyRequest, isRefresh: true);
    });
  }

  /// Widget phần Header (Bộ lọc)
  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(child: _buildDateTimeRangeSelector()),
            const SizedBox(width: 8),
            Expanded(child: widget.isMyRequest ? _buildStatusFilter() : _buildManagerStatusFilter()),
          ],
        ),
      );

  /// Bộ chọn khoảng thời gian có cả giờ (From - To)
  Widget _buildDateTimeRangeSelector() {
    return Obx(() {
      final hasRange = _controller.startDate != null && _controller.endDate != null;

      return InkWell(
        onTap: () async {
          final result = await CustomDialogDateTimer.showDateRangePickerDialog(
            context,
            title: 'Chọn khung thời gian',
            initialStartDate: _controller.startDate,
            initialEndDate: _controller.endDate,
          );

          if (result != null) {
            // if (result.endDate.isBefore(result.startDate)) {
            //   CustomSnackbar.showCustomSnackBar(
            //     context,
            //     'Thời gian kết thúc phải lớn hơn thời gian bắt đầu!',
            //     SnackbarType.warning,
            //   );
            //   return;
            // }
            _controller.setStartDate(result.startDate);
            _controller.setEndDate(result.endDate);
            _controller.getListOT(widget.isMyRequest, isRefresh: true);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Row(
            children: [
              Expanded(
                child: hasRange
                    ? Text(
                        '${_formatDateTime(_controller.startDate!)} - ${_formatDateTime(_controller.endDate!)}',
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
                        _controller.getListOT(widget.isMyRequest, isRefresh: true);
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
                  : Icon(Icons.access_time, size: 18, color: Colors.grey.shade600),
            ],
          ),
        ),
      );
    });
  }

  /// Bộ lọc trạng thái cho nhân viên (người gửi yêu cầu OT)
  Widget _buildStatusFilter() {
    return Obx(() {
      return InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            builder: (_) => StatusDialog(
              initStatus: _controller.otStatus,
              onTap: (status) {
                _controller.setStatus(status);
                _controller.getListOT(widget.isMyRequest, isRefresh: true);
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _controller.otStatus.title,
                  style: TextStyles.caption.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade600, size: 20),
            ],
          ),
        ),
      );
    });
  }

  /// Bộ lọc trạng thái cho quản lý duyệt OT
  Widget _buildManagerStatusFilter() {
    return Obx(() {
      return InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            builder: (_) => StatusManagerDialog(
              initStatus: _controller.otManagerStatus,
              onTap: (status) {
                _controller.setManagerStatus(status);
                _controller.getListOT(widget.isMyRequest, isRefresh: true);
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _controller.otManagerStatus.title,
                  style: TextStyles.caption.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade600, size: 20),
            ],
          ),
        ),
      );
    });
  }

  /// Định dạng ngày + giờ (hh:mm dd/MM/yyyy)
  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        'Quản lý OT',
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Get.toNamed(Routes.overtimeAdd);
              if (result == true) {
                _controller.getListOT(widget.isMyRequest, isRefresh: true);
              }
            },
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Divider(
              height: 1,
              color: AppColors.gray.withValues(alpha: 0.3),
            ),
          ),
          Expanded(
            child: Obx(
              () => SmartRefresher(
                controller: _controller.listController,
                enablePullUp: true,
                header: const WaterDropHeader(
                  complete: Text(''),
                  completeDuration: Duration(milliseconds: 1),
                ),
                footer: const ClassicFooter(noDataText: '', idleText: ''),
                onRefresh: () => _controller.getListOT(widget.isMyRequest, isRefresh: true),
                onLoading: () => _controller.getListOT(widget.isMyRequest),
                child: _controller.listOT.isEmpty
                    ? const Center(child: Text('Không có dữ liệu OT'))
                    : ListView.builder(
                        itemCount: _controller.listOT.length,
                        itemBuilder: (_, index) {
                          final ot = _controller.listOT[index];
                          return ItemOvertime(
                            overTime: ot,
                            isMyRequest: widget.isMyRequest,
                            onTap: () async {
                              final result = await Get.toNamed(
                                Routes.overTimeDetail,
                                arguments: {
                                  "overtime": ot,
                                  "isMyRequest": widget.isMyRequest,
                                },
                              );
                              if (result == true) {
                                _controller.getListOT(widget.isMyRequest, isRefresh: true);
                              }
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
}
