import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/attendance_history/attendance_history_model.dart';
import 'package:base_getx/presentation/attendance_history/attendance_history_controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AttendanceHistoryPage extends StatefulWidget {
  const AttendanceHistoryPage({super.key});

  @override
  State<AttendanceHistoryPage> createState() => _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends State<AttendanceHistoryPage> {
  late final AttendanceHistoryController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(AttendanceHistoryController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar('Lịch sử chấm công'),
      body: Obx(() {
        if (controller.isFetching.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final grouped = controller.groupbyDate(controller.records);
        return SmartRefresher(
          controller: controller.refreshController,
          enablePullUp: true,
          onRefresh: controller.onRefresh,
          onLoading: controller.onLoadMore,
          child: grouped.isEmpty
              ? const Center(child: Text('Không có lịch sử chấm công'))
              : ListView(
                  children: grouped.entries.expand((entry) {
                    return [
                      buildHeader(entry.key),
                      ...entry.value.map((record) => buildItem(record)),
                    ];
                  }).toList(),
                ),
        );
      }),
    );
  }

  Widget buildHeader(dateStr) {
    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final yesterday = DateFormat('dd/MM/yyyy').format(DateTime.now().subtract(const Duration(days: 1)));
    String title;
    if (dateStr == today) {
      title = 'Hôm nay';
    } else if (dateStr == yesterday) {
      title = 'Hôm qua';
    } else {
      title = dateStr;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(title, style: TextStyles.title),
    );
  }

  Widget buildItem(Result record) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Card(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.access_time, color: Color(0xFF8D2929)),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  record.timestamp != null
                      ? DateFormat('HH:mm:ss dd/MM/yyyy').format(record.timestamp!)
                      : 'Không có thời gian',
                  style: TextStyles.bodyText.copyWith(color: AppColors.primary),
                ),
                Text(
                  record.userId ?? "Không rõ",
                  style: TextStyles.bodyText,
                ),
                Text('Thiết bị: ${record.deviceId ?? "Không rõ"}'),
                Text('Vị trí: ${record.locationId ?? "Không rõ"}'),
                const SizedBox(height: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
