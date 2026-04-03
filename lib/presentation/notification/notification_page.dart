import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/notification/notification_model.dart';
import 'package:base_getx/presentation/notification/controller/notification_controller.dart';
import 'package:base_getx/config/notification/notification_router_helper.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late NotificationController _controller;

  final List<String> tabs = [
    AppStrings.notificationAll,
    AppStrings.notificationUnRead,
    AppStrings.notificationRead,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);

    _controller = NotificationController();

    if (Get.isRegistered<NotificationController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.initData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget buildNotificationItem({
    required String icon,
    required String title,
    required String subtitle,
    bool boldTitle = false,
    bool hasClose = true,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
        color: boldTitle ? AppColors.gray.withValues(alpha: 0.25) : Colors.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            icon,
            color: AppColors.primary,
            height: 28,
            width: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: boldTitle ? TextStyles.text14 : TextStyles.bodyText,
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyles.bodyText),
              ],
            ),
          ),
          if (hasClose)
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.close, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }

  Widget _buildCustomFooter() {
    return const ClassicFooter(
      loadingText: 'Đang tải thêm...',
      noDataText: 'Không còn thông báo nào nữa',
      failedText: 'Tải thất bại! Nhấn để thử lại.',
      canLoadingText: 'Kéo lên để tải thêm',
      idleText: 'Kéo lên để tải thêm',
    );
  }

  Widget buildNotificationList({
    required List<NotificationModel> notifications,
    required RefreshController controller,
    required NotificationState state,
  }) {
    final grouped = _controller.groupByDate(notifications);

    return SmartRefresher(
      controller: controller,
      enablePullDown: true,
      enablePullUp: _controller.canLoadMore(state),
      onRefresh: () async {
        await _controller.getNotification(state: state, isRefresh: true);
        controller.refreshCompleted();
      },
      onLoading: () async {
        await _controller.getNotification(state: state);
        if (_controller.canLoadMore(state)) {
          controller.loadComplete();
        } else {
          controller.loadNoData();
        }
      },
      footer: _buildCustomFooter(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: grouped.entries.expand((entry) {
          final dateLabel = entry.key;
          final items = entry.value;

          return [
            Text(dateLabel, style: TextStyles.text14),
            const SizedBox(height: 12),
            ...items.map(
              (item) => InkWell(
                onTap: () {
                  if (state == NotificationState.all || state == NotificationState.not_viewed) {
                    _controller.markNotificationViewed(item.id ?? 0);
                  }
                  NotificationRouterHelper.handleNotification(item.data);
                },
                child: buildNotificationItem(
                  icon: notificationIcon(item.data?.type),
                  title: item.name ?? '',
                  subtitle: item.message ?? '',
                  boldTitle: item.state != 'viewed',
                  hasClose: false,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ];
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        AppStrings.titleNotification, //   bottom: TabBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Container(
            color: Colors.white, // màu nền của TabBar
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grayText,
              indicatorColor: AppColors.primary,
              tabs: tabs.map((t) => Tab(text: t)).toList(),
            ),
          ),
        ),
      ),
      // appBar:AppBar(
      //   title: const Text('Thông báo'),
      //   bottom: TabBar(
      //     controller: _tabController,
      //     labelColor: Colors.red,
      //     unselectedLabelColor: Colors.black,
      //     indicatorColor: Colors.white,
      //     tabs: tabs.map((t) => Tab(text: t)).toList(),
      //   ),
      // ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TẤT CẢ
          Obx(() {
            if (_controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            return buildNotificationList(
              notifications: _controller.allNotifications,
              controller: _controller.allRefreshController,
              state: NotificationState.all,
            );
          }),
          // CHƯA ĐỌC
          Obx(() {
            if (_controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            return buildNotificationList(
              notifications: _controller.notViewedNotifications,
              controller: _controller.notViewedRefreshController,
              state: NotificationState.not_viewed,
            );
          }),

          // ĐÃ ĐỌC
          Obx(() {
            if (_controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            return buildNotificationList(
              notifications: _controller.viewedNotifications,
              controller: _controller.viewedRefreshController,
              state: NotificationState.viewed,
            );
          }),
        ],
      ),
    );
  }
}
String notificationIcon(String? type) {
  switch (type) {
    case 'leave':
      return Assets.images.iconsNoti.notiLeave.path;

    case 'overtime_detail':
      return Assets.images.iconsNoti.notiOvertime.path;

    case 'mission_detail':
      return Assets.images.iconsNoti.noti.path;

    case 'hr.adjustment.time':
      return Assets.images.iconsNoti.notiAdjustmentTime.path;

    case 'payment.request':
      return Assets.images.iconsNoti.notiPayment.path;

    case 'training':
      return Assets.images.iconsNoti.notiTraining.path;

    case 'wfh':
      return Assets.images.iconsNoti.notiWorkFromHome.path;

    case 'business_trip':
      return Assets.images.iconsNoti.notiBusinessTrip.path;

    default:
      return Assets.images.iconsNoti.noti.path;
  }
}