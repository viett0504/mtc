import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/search_not_found_widget.dart';
import 'package:base_getx/presentation/change_shifts/change_shifts_controller.dart';
import 'package:base_getx/presentation/change_shifts/widgets/item_proposed_shift.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_dialog_date_timer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
// Import cho model ChangeShiftStatus (cần thiết cho StatusShiftDialog)
// Giả định model này nằm ngoài file này.
// import 'package:base_getx/core/models/change_shift/change_shift_status.dart';

class ChangeShiftsPage extends StatefulWidget {
  const ChangeShiftsPage({super.key});

  @override
  State<ChangeShiftsPage> createState() => _ChangeShiftsPageState();
}

class _ChangeShiftsPageState extends State<ChangeShiftsPage> {
  late final ChangeShiftsController _controller;
  // Biến lưu trữ vai trò của người dùng (lấy từ arguments khi navigate).
  late final String userIs;

  @override
  void initState() {
    super.initState();
    // Lấy vai trò người dùng (ví dụ: 'requester', 'approver') từ arguments.
    userIs = Get.arguments as String;
    // Khởi tạo Controller.
    _controller = Get.put(ChangeShiftsController());

    // Đảm bảo UI đã được render xong trước khi gọi API lần đầu.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Tải danh sách đề nghị đổi ca, force refresh.
      _controller.getProposedShifts(userIs, isRefresh: true);
    });
  }

  // Widget xây dựng phần header chứa bộ lọc (Khoảng thời gian và Trạng thái).
  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            // Bộ lọc Khoảng thời gian
            Expanded(
              child: _buildDateRangeSelectorFull(),
            ),
            const SizedBox(width: 8),
            // Bộ lọc Trạng thái
            Expanded(
              child: _buildStatusFilterFull(),
            ),
          ],
        ),
      );

  // Widget xây dựng bộ chọn Khoảng thời gian đầy đủ.
  Widget _buildDateRangeSelectorFull() {
    return Obx(() {
      final hasDateRange = _controller.startDate != null && _controller.endDate != null;

      return InkWell(
        onTap: () async {
          // Hiển thị dialog chọn khoảng thời gian
          final result = await CustomDialogDateTimer.showDateRangePickerDialog(
            context,
            title: 'Chọn khoảng thời gian',
            initialStartDate: _controller.startDate,
            initialEndDate: _controller.endDate,
          );

          if (result != null) {
            // Cập nhật ngày bắt đầu và ngày kết thúc trong Controller
            _controller.setStartDate(result.startDate);
            _controller.setEndDate(result.endDate);
            // Tải lại danh sách với bộ lọc mới
            _controller.getProposedShifts(userIs, isRefresh: true);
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
                child: hasDateRange
                    ? Text(
                        // Hiển thị khoảng thời gian đã chọn
                        '${_formatDateFull(_controller.startDate!)} - ${_formatDateFull(_controller.endDate!)}',
                        style: TextStyles.caption.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : Text(
                        // Hiển thị placeholder nếu chưa chọn
                        'Chọn khoảng thời gian',
                        style: TextStyles.caption.copyWith(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              if (hasDateRange)
                // Nút xóa (clear) bộ lọc ngày
                InkWell(
                  onTap: () {
                    _controller.setStartDate(null);
                    _controller.setEndDate(null);
                    _controller.getProposedShifts(userIs, isRefresh: true);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.clear,
                      size: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                )
              else
                // Icon Lịch
                Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: Colors.grey.shade600,
                ),
            ],
          ),
        ),
      );
    });
  }

  // Widget xây dựng bộ chọn Trạng thái (Status) đầy đủ.
  Widget _buildStatusFilterFull() {
    return Obx(() {
      return InkWell(
        onTap: () async {
          // Hiển thị Bottom Sheet chọn trạng thái
          showModalBottomSheet(
            context: context,
            builder: (_) => StatusShiftDialog(
              initStatus: _controller.selectedStatus,
              statuses: _controller.statusList,
              onTap: (status) {
                // Cập nhật trạng thái và tải lại danh sách
                _controller.setSelectedStatus(status);
                _controller.getProposedShifts(userIs, isRefresh: true);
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
                  // Hiển thị trạng thái đang chọn
                  _controller.selectedStatus.value,
                  style: TextStyles.caption.copyWith(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // Icon mũi tên chỉ xuống
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.grey.shade600,
                size: 20,
              ),
            ],
          ),
        ),
      );
    });
  }

  // Hàm tiện ích định dạng DateTime thành chuỗi "DD/MM/YYYY".
  String _formatDateFull(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        'Đề nghị đổi ca',
        actions: [
          // Nút Thêm (+) Đề nghị
          IconButton(
            onPressed: () async {
              var shiftStates = _controller.listShiftOptionModel;
              // Kiểm tra xem có dữ liệu loại yêu cầu ca (shift option) không
              if ((shiftStates).isNotEmpty) {
                // Điều hướng đến trang Thêm đề nghị
                final result = await Get.toNamed(
                  Routes.changeShiftsAdd,
                  arguments: shiftStates,
                );
                // Nếu trang thêm đề nghị trả về 'true' (tạo thành công) thì refresh
                if (result == true) {
                  _controller.getProposedShifts(userIs, isRefresh: true);
                }
              } else {
                EasyLoading.showError('Không có dữ liệu loại yêu cầu');
              }
            },
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(), // Hiển thị phần Bộ lọc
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
                // Widget kéo xuống làm mới và tải thêm
                controller: _controller.listController,
                enablePullUp: false, // Chỉ bật Pull-to-Refresh, không bật Load More
                header: const WaterDropHeader(
                  complete: Text(''),
                  completeDuration: Duration(milliseconds: 1),
                ),
                onRefresh: () => _controller.getProposedShifts(userIs, isRefresh: true), // Hàm xử lý Refresh
                child: _controller.listShifts.isEmpty
                    ? const SearchNotFoundWidget(
                        // Hiển thị khi danh sách rỗng
                        message:
                            "Không tìm thấy đơn đổi ca", // Lưu ý: Message đang để là "đơn OT", nên sửa thành "đơn đổi ca"
                      )
                    : ListView.builder(
                        // Xây dựng danh sách đề nghị
                        itemCount: _controller.listShifts.length,
                        itemBuilder: (_, index) {
                          final shift = _controller.listShifts[index];
                          return ItemProposedShift(
                            shift: shift,
                            onTap: () async {
                              // Chuyển đến trang Chi tiết đề nghị
                              final result = await Get.toNamed(
                                Routes.changeShiftsDetail,
                                arguments: {
                                  'id': shift.id,
                                  'userIs': userIs,
                                },
                              );
                              // Nếu trang chi tiết trả về 'true' (có thay đổi/cập nhật) thì refresh
                              if (result == true) {
                                _controller.getProposedShifts(
                                  userIs,
                                  isRefresh: true,
                                );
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

// Dialog Bottom Sheet để chọn trạng thái của đơn đổi ca.
class StatusShiftDialog extends StatelessWidget {
  final Function(ChangeShiftStatus) onTap; // Callback khi chọn trạng thái
  final ChangeShiftStatus? initStatus; // Trạng thái ban đầu đang chọn
  final List<ChangeShiftStatus> statuses; // Danh sách các trạng thái có thể chọn

  const StatusShiftDialog({
    super.key,
    required this.onTap,
    this.initStatus,
    required this.statuses,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Chọn trạng thái',
            style: TextStyles.title.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: statuses.length,
              itemBuilder: (context, index) {
                final status = statuses[index];
                return ListTile(
                  title: Text(status.value),
                  onTap: () {
                    onTap(status); // Gọi callback khi chọn
                    Navigator.pop(context); // Đóng dialog
                  },
                  // Hiển thị icon check nếu đây là trạng thái đang được chọn
                  trailing:
                      initStatus?.key == status.key ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
