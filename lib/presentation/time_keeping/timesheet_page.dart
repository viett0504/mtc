import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/time_keeping/controllers/timesheet_controller.dart';
import 'package:base_getx/presentation/time_keeping/widgets/my_calendar.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class TimeKeepingPage extends StatefulWidget {
  const TimeKeepingPage({super.key});

  @override
  State<TimeKeepingPage> createState() => _TimeKeepingPageState();
}

class _TimeKeepingPageState extends State<TimeKeepingPage>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final TimeKeepingController _controller;
  String selectedDate = "${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year}";

  // Animation controller cho pull to refresh
  late AnimationController _refreshAnimationController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(TimeKeepingController(), permanent: true);
    _controller.getTimeV2(DateTime.now());

    _refreshAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _refreshAnimationController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    _refreshAnimationController.forward();
    await _controller.refreshCurrentMonth();
    _refreshAnimationController.reverse();
  }

  // Format thời gian với giây
  String _formatTimeWithSeconds(DateTime time) {
    return DateFormat('HH:mm:ss').format(time);
  }

  // Format ngày tháng
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        'Bảng chấm công',
        actions: [
          // Nút refresh thủ công
          IconButton(
            icon: RotationTransition(
              turns: Tween(begin: 0.0, end: 1.0).animate(_refreshAnimationController),
              child: const Icon(Icons.refresh, color: Colors.white),
            ),
            onPressed: _handleRefresh,
            tooltip: 'Làm mới dữ liệu',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppColors.darkBackground,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                // Thông tin thời gian thực
                _buildRealtimeInfoCard(),
                const SizedBox(height: 12),

                // // Thống kê tổng quan
                // _buildStatisticsCard(),
                // const SizedBox(height: 12),

                // Lịch chấm công
                _buildStaticSection(
                  'Chi tiết ngày công',
                  _buildDetailContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Card hiển thị thông tin thời gian thực
  Widget _buildRealtimeInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.darkBackground.withOpacity(0.5), AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: StreamBuilder(
        stream: Stream.periodic(const Duration(seconds: 1)),
        builder: (context, snapshot) {
          final now = DateTime.now();
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thời gian hiện tại',
                        style: TextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatTimeWithSeconds(now),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.access_time,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(now),
                    style: TextStyles.caption.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // Card thống kê tổng quan
//   Widget _buildStatisticsCard() {
//     return Obx(() {
//       final response = _controller.attendanceResponse.value;

//       // Tính toán thống kê từ dữ liệu
//       int totalWorkDays = 0;
//       int checkedInDays = 0;
//       int errorDays = 0;
//       int notCheckedDays = 0;

//       response?.result.forEach((key, value) {
//         if (value.work.isNotEmpty && value.work.first.isWorkingDay == true) {
//           totalWorkDays++;
//           final color = value.work.first.color.toLowerCase();
//           if (color == '#18f531') {
//             checkedInDays++;
//           } else if (color == '#f51818') {
//             errorDays++;
//           } else {
//             notCheckedDays++;
//           }
//         }
//       });

//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.shade200,
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.analytics_outlined, color: Colors.blue.shade600),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Thống kê tháng ${_controller.focusDate.month}/${_controller.focusDate.year}',
//                   style: TextStyles.caption.copyWith(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildStatItem(
//                     icon: Icons.calendar_today,
//                     label: 'Tổng ngày công',
//                     value: totalWorkDays.toString(),
//                     color: Colors.blue,
//                   ),
//                 ),
//                 Expanded(
//                   child: _buildStatItem(
//                     icon: Icons.check_circle,
//                     label: 'Đã chấm',
//                     value: checkedInDays.toString(),
//                     color: Colors.green,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildStatItem(
//                     icon: Icons.error,
//                     label: 'Lỗi',
//                     value: errorDays.toString(),
//                     color: Colors.red,
//                   ),
//                 ),
//                 Expanded(
//                   child: _buildStatItem(
//                     icon: Icons.pending,
//                     label: 'Chưa chấm',
//                     value: notCheckedDays.toString(),
//                     color: Colors.orange,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       );
//     });
//   }

//   Widget _buildStatItem({
//     required IconData icon,
//     required String label,
//     required String value,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       margin: const EdgeInsets.symmetric(horizontal: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: color, size: 24),
//           const SizedBox(height: 8),
//           Text(
//             value,
//             style: TextStyle(
//               color: color,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyles.caption.copyWith(
//               fontSize: 11,
//               color: Colors.grey.shade700,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

  Widget _buildStaticSection(String title, Widget content) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12.0, left: 12, right: 12),
            child: Row(
              children: [
                Icon(Icons.calendar_month, color: Colors.blue.shade600),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyles.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
            child: content,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailContent() {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: GetBuilder(
        init: _controller,
        builder: (controller) {
          return Obx(
            () => Stack(
              children: [
                MyCalendar(
                  key: const PageStorageKey<String>('calendar_key'),
                  attendanceResponse: controller.attendanceResponse.value,
                  focusDate: controller.focusDate,
                  onPageChange: (dateTime) {
                    controller.focusDate = dateTime;
                    controller.getTimeV2(dateTime);
                  },
                ),
                // if (controller.isLoading.value)
                //   Positioned.fill(
                //     child: Container(
                //       decoration: BoxDecoration(
                //         color: Colors.white.withOpacity(0.8),
                //         borderRadius: BorderRadius.circular(12),
                //       ),
                //       child: Center(
                //         child: Column(
                //           mainAxisSize: MainAxisSize.min,
                //           children: [
                //             CircularProgressIndicator(
                //               color: Colors.blue.shade600,
                //             ),
                //             const SizedBox(height: 12),
                //             Text(
                //               'Đang tải dữ liệu...',
                //               style: TextStyles.caption.copyWith(
                //                 color: Colors.grey.shade700,
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MonthFilterController extends GetxController {
  var selectedYear = DateTime.now().year.obs;
  var selectedMonth = DateTime.now().month.obs;

  @override
  void onInit() {
    selectedMonth.value = DateTime.now().month;
    super.onInit();
  }

  void selectMonth(int month) {
    selectedMonth.value = month;
    update();
  }

  void incrementYear() {
    selectedYear.value++;
    update();
  }

  void decrementYear() {
    if (selectedYear.value > 2000) {
      selectedYear.value--;
      update();
    }
  }
}
