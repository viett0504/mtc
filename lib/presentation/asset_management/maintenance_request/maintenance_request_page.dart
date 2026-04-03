import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_model.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_detail/maintenance_detail_page.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/widgets/maintenance_item.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_request_controller.dart';

class MaintenanceRequest extends StatefulWidget {
  const MaintenanceRequest({super.key});

  @override
  State<MaintenanceRequest> createState() => _MaintenanceRequestState();
}

class _MaintenanceRequestState extends State<MaintenanceRequest> {
  final controller = Get.put(MaintenanceRequestController());

  final selectedStatus = MaintenanceStatus.all.obs;

  @override
  void initState() {
    super.initState();
    controller.getMaintenanceRequestList(''); // ✅ all
  }

  void showStatusBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Obx(() {
          final current = selectedStatus.value;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 6),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _statusTile(ctx, MaintenanceStatus.all, current),
                  _statusTile(ctx, MaintenanceStatus.draft, current),
                  _statusTile(ctx, MaintenanceStatus.inProgress, current),
                  _statusTile(ctx, MaintenanceStatus.done, current),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Widget _statusTile(
    BuildContext ctx,
    MaintenanceStatus value,
    MaintenanceStatus current,
  ) {
    return ListTile(
      title: Text(statusLabel(value)),
      trailing: current == value
          ? const Icon(Icons.check, color: Color(0xFF8D2929))
          : null,
      onTap: () {
        selectedStatus.value = value;

        final apiState = statusApiValue(value);
        controller.getMaintenanceRequestList(apiState);

        Navigator.pop(ctx);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CustomAppBar(
          'Yêu cầu bảo trì',
          showSearchButton: true,
          searchHintText: 'Tìm theo tên hoặc mã tài sản',
          onSearch: (query) {
            // TODO: controller.search(query);
          },
        ),
        body: Column(
          children: [
            const SizedBox(height: 6),
            const TabBar(
              isScrollable: false,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: TextStyles.caption,
              unselectedLabelStyle: TextStyles.bodyText,
              labelColor: Color(0xFF8D2929),
              unselectedLabelColor: Colors.black,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(width: 2, color: Color(0xFF8C2F2F)),
              ),
              dividerColor: Color(0xFFE6E8EC),
              dividerHeight: 1,
              tabs: [
                Tab(text: 'Tất cả'),
                Tab(text: 'Tôi giao'),
                Tab(text: 'Tôi phải làm'),
              ],
            ),
            const SizedBox(height: 10),

            // Filter trạng thái
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Trạng thái', style: TextStyle(fontSize: 14)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: showStatusBottomSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Obx(() => Text(
                                statusLabel(selectedStatus.value),
                                style: const TextStyle(fontSize: 16),
                              )),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tabs list
            const Expanded(
              child: TabBarView(
                physics: BouncingScrollPhysics(),
                children: [
                  MaintenanceListPage(filterType: MaintenanceFilterType.all),
                  MaintenanceListPage(filterType: MaintenanceFilterType.assigned),
                  MaintenanceListPage(filterType: MaintenanceFilterType.todo),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: ButtonWidget(
              isActive: true,
              title: 'Tạo yêu cầu bảo trì',
              onPress: () {
                Get.toNamed('/addMaintenancePage');
              },
            ),
          ),
        ),
      ),
    );
  }
}

enum MaintenanceFilterType { all, assigned, todo }

class MaintenanceListPage extends StatefulWidget {
  final MaintenanceFilterType filterType;
  const MaintenanceListPage({super.key, required this.filterType});

  @override
  State<MaintenanceListPage> createState() => _MaintenanceListPageState();
}

class _MaintenanceListPageState extends State<MaintenanceListPage>
    with AutomaticKeepAliveClientMixin {
  late final MaintenanceRequestController controller;
  final RefreshController _refreshController = RefreshController();

  @override
  void initState() {
    super.initState();
    controller = Get.find<MaintenanceRequestController>();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Container(
      color: Colors.white,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Lọc dữ liệu theo tab
        final allItems = controller.data;
        final items = _filterItems(allItems, widget.filterType);

        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 50),
                SvgPicture.asset(
                    Assets.images.iconsAsset.icNoMaintenanceRequest.path),
                const SizedBox(height: 20),
                const Text('Không có yêu cầu bảo trì'),
              ],
            ),
          );
        }

        return SmartRefresher(
          controller: _refreshController,
          onRefresh: () async {
            final parent =
                context.findAncestorStateOfType<_MaintenanceRequestState>();
            final apiState = statusApiValue(
                parent?.selectedStatus.value ?? MaintenanceStatus.all);
            await controller.getMaintenanceRequestList(apiState);
            _refreshController.refreshCompleted();
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final e = items[i];
              
              print('DEBUG: Item ${e.name} - state = ${e.state}'); // Debug log

              return MaintenanceRequestItem(
                data: e,
                onTap: () => Get.to(() => MaintenanceDetailPage(
                      maintenanceId: e.id ?? 0,
                      state: e.state ?? '',
                    )),
              );
            },
          ),
        );
      }),
    );
  }

  List<MaintenanceRequestDatum> _filterItems(
    List<MaintenanceRequestDatum> items,
    MaintenanceFilterType filterType,
  ) {
    switch (filterType) {
      case MaintenanceFilterType.all:
        return items;
      case MaintenanceFilterType.assigned:
        return items.where((item) => item.isManager == true).toList();
      case MaintenanceFilterType.todo:
        return items.where((item) => item.isWorker == true).toList();
    }
  }

  @override
  bool get wantKeepAlive => true;
}

enum MaintenanceStatus { all, draft, inProgress, done }

String statusLabel(MaintenanceStatus s) {
  switch (s) {
    case MaintenanceStatus.all:
      return 'Tất cả';
    case MaintenanceStatus.draft:
      return 'Đã phân công';
    case MaintenanceStatus.inProgress:
      return 'Đang thực hiện';
    case MaintenanceStatus.done:
      return 'Hoàn thành';
  }
}

String statusApiValue(MaintenanceStatus s) {
  switch (s) {
    case MaintenanceStatus.all:
      return '';
    case MaintenanceStatus.draft:
      return 'draft';
    case MaintenanceStatus.inProgress:
      return 'in_progress';
    case MaintenanceStatus.done:
      return 'done';
  }
}
