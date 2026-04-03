import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_detail_model.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_request_controller.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/widgets/chip.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:face_checkin_library/widget/app_bar.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_detail/maintenance_detail_controller.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/widgets/image_preview_dialog.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class MaintenanceDetailPage extends StatefulWidget {
  final int maintenanceId;
  final String state;
  const MaintenanceDetailPage(
      {Key? key, required this.maintenanceId, required this.state})
      : super(key: key);

  @override
  State<MaintenanceDetailPage> createState() => _MaintenanceDetailPageState();
}

class _MaintenanceDetailPageState extends State<MaintenanceDetailPage> {
  late final MaintenanceRequestController controller;
  final RefreshController _refreshController = RefreshController();
  @override
  void initState() {
    super.initState();

    final tag = widget.maintenanceId.toString();
    
    print('🔍 [DetailPage] Init with maintenanceId: ${widget.maintenanceId}, state: ${widget.state}');

    if (!Get.isRegistered<MaintenanceDetailController>(tag: tag)) {
      Get.put(
        MaintenanceDetailController(maintenanceRequestId: widget.maintenanceId),
        tag: tag,
      );
    }

    controller = Get.isRegistered<MaintenanceRequestController>(tag: tag)
        ? Get.find<MaintenanceRequestController>(tag: tag)
        : Get.put(MaintenanceRequestController(), tag: tag);

    print('🔍 [DetailPage] Calling getMaintenanceRequestDetail...');
    controller.getMaintenanceRequestDetail(widget.maintenanceId);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFFFFFFF),
          appBar: const CustomAppBar('Chi tiết yêu cầu bảo trì'),
          body: Obx(() {
            final detail = controller.detail.value;

            if (controller.isLoading.value && detail == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.error.value != null) {
              return Center(child: Text('Lỗi: ${controller.error.value}'));
            }

            if (detail == null) {
              return const Center(child: Text("Không tìm thấy dữ liệu"));
            }

            final works = detail.workIds ?? const <WorkId>[];

            return SmartRefresher(
              controller: _refreshController,
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Thông tin bảo trì", style: TextStyles.title),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE9E9E9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(detail),
                          const SizedBox(height: 24),
                          _buildSection(
                            title: 'Thời gian',
                            children: [
                              _buildInfoRow(
                                label: 'Ngày yêu cầu:',
                                value: '${detail.requestDate}' ?? "--",
                              ),
                              _buildInfoRow(
                                label: 'Thời lượng:',
                                value: '${detail.duration}' ?? "--",
                              ),
                              _buildInfoRow(
                                label: 'Ngày hoàn thành:',
                                value: '${detail.requestDateEnd}' ?? "--",
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            title: 'Người phụ trách',
                            children: [
                              _buildPersonRow(
                                icon: Icons.build,
                                label:
                                    '${detail.maintenanceTeamId?.name}' ?? "--",
                              ),
                              _buildPersonRow(
                                icon: Icons.engineering,
                                label: '${detail.userId?.name}' ?? '--',
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            title: 'Mô tả công việc',
                            children: [
                              Text('${detail.description}' ?? "--",
                                  style: TextStyles.caption2),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text("Phân công công việc", style: TextStyles.title),
                    const SizedBox(height: 10),
                    (detail.workIds == null || detail.workIds!.isEmpty)
                        ? Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: const Color(0xFFE9E9E9)),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: 50),
                                  Image(
                                    image: AssetImage(
                                        Assets.images.iconsAsset.img.path),
                                    height: 150,
                                    width: 150,
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                      'Không có phân công công việc nào'),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: works.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              final work = works[index];
                              final detail = controller.detail.value;
                              return _JobCard(
                                data: work,
                                onDetailTap: () {
                                  Get.toNamed(
                                    Routes.workDetailPage,
                                    arguments: {
                                      'work': work,
                                      'maintenanceType':
                                          detail?.maintenanceType,
                                      'assetName': detail?.equipmentId?.name,
                                      'assetCode': detail?.equipmentId?.name,
                                      'requestDate': detail?.requestDate,
                                      'systemRegistryId': detail?.companyId?.id,
                                      'maintenanceId': widget.maintenanceId,
                                    },
                                  );
                                },
                              );
                            },
                          ),
                  ],
                ),
              ),
              onRefresh: () async {
                await controller
                    .getMaintenanceRequestDetail(widget.maintenanceId);
                _refreshController.refreshCompleted();
              },
            );
          }),
          bottomNavigationBar: Obx(() {
            if (controller.isLoading.value) {
              return const SizedBox.shrink();
            }
            final isDone = widget.state.toLowerCase() == 'done';
            final showAssignButton = !isDone;

            return showAssignButton
                ? Container(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: Container(
                      height: 70,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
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
                        title: 'Phân công công việc',
                        onPress: () async {
                          final result = await Get.toNamed(
                            "/assignWorkPage",
                            arguments: {'maintenanceId': widget.maintenanceId},
                          );
                          if (result == true) {
                            controller.getMaintenanceRequestDetail(
                                widget.maintenanceId);
                          }
                        },
                      ),
                    ))
                : const SizedBox.shrink();
          }),
        ));
  }

  Widget _buildHeader(MaintenanceRequestDetailData? data) {
    final typeChip = MaintenanceRequestChips.typeChip(data?.maintenanceType);
    final statusChip = MaintenanceRequestChips.statusChip(widget.state);

    print('DEBUG: widget.state = ${widget.state}'); // Debug log

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${data?.name}', style: TextStyles.title),
        const SizedBox(height: 12),
        Row(
          children: [
            typeChip,
            const Spacer(),
            if (statusChip != null) statusChip,
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoRow(
          label: 'Tài sản bảo trì:',
          value: '${data?.equipmentId?.name}',
        ),
        _buildInfoRow(
          label: 'Lịch bảo trì:',
          value: '${data?.scheduleId?.name}' ?? '--',
        ),
        _buildInfoRow(
          label: 'Danh mục:',
          value: '${data?.categoryId?.name}' ?? '--',
        ),
        _buildInfoRow(
          label: 'Kiểu bảo trì:',
          value: MaintenanceRequestChips.typeLabel(data?.maintenanceType),
        ),
        _buildInfoRow(
          label: 'Ngày hoàn thành:',
          value: priorityText(data?.priority),
        ),
      ],
    );
  }

  String priorityText(int? p) {
    switch (p) {
      case 1:
        return 'Thấp';
      case 2:
        return 'Trung bình';
      case 3:
        return 'Cao';
      case 4:
        return 'Khẩn cấp';
      default:
        return '--';
    }
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyles.title),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyles.caption2),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: TextStyles.caption2),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonRow({
    required IconData icon,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(label, style: TextStyles.caption2),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final WorkId? data;
  final VoidCallback? onDetailTap;

  const _JobCard({
    this.data,
    this.onDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusChip = MaintenanceRequestChips.statusChip(data?.state);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9E9E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${data?.name}' ?? "--",
                  style: TextStyles.title,
                ),
              ),
              const SizedBox(width: 10),
              if (statusChip != null) statusChip,
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Phụ trách: ${data?.userId?.name ?? '--'}',
            style: TextStyles.caption2,
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Text('Mô tả công việc', style: TextStyles.title),
          const SizedBox(height: 6),
          Text(
            data?.description ?? '--',
            style: TextStyles.caption2,
          ),
          const SizedBox(height: 12),
          _ResultTabs(result: data),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: onDetailTap,
              child: const Text(
                'Chi tiết công việc',
                style: TextStyle(
                  color: Color(0xFF8D2929),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultTabs extends StatelessWidget {
  final WorkId? result;
  const _ResultTabs({this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TabBar(
          labelColor: Color(0xFF8D2929),
          unselectedLabelColor: Color(0xFF111827),
          indicatorColor: Color(0xFF8D2929),
          indicatorWeight: 2,
          tabs: [
            Tab(text: 'Kết quả'),
            Tab(text: 'Hình ảnh / Video'),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 280,
          child: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _ResultText(result: result),
              _MediaPlaceholder(result: result),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultText extends StatelessWidget {
  final WorkId? result;
  const _ResultText({this.result});

  @override
  Widget build(BuildContext context) {
    final conclusion = (result?.conclusion ?? '--').trim();
    final problem = (result?.problem ?? '--').trim();
    final cause = (result?.cause ?? '--').trim();
    final solution = (result?.solution ?? '--').trim();
    final notes = (result?.notes ?? '--').trim();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _kv('Vấn đề:', problem),
          _kv('Nguyên nhân:', cause),
          _kv('Giải pháp:', solution),
          _kv('Kết luận:', conclusion),
          _kv('Ghi chú:', notes),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 14.5,
            color: Color(0xFF111827),
            height: 1.35,
          ),
          children: [
            TextSpan(
                text: '$k ',
                style:
                    TextStyles.caption2.copyWith(fontWeight: FontWeight.w500)),
            TextSpan(text: v, style: TextStyles.caption2),
          ],
        ),
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  final WorkId? result;
  const _MediaPlaceholder({this.result});

  @override
  Widget build(BuildContext context) {
    List<String> _safeUrlList(dynamic v) {
      if (v == null || v == false) return [];
      if (v is String) return [v.trim()];
      if (v is List) {
        return v
            .map((item) {
              if (item is Map && item.containsKey('datas')) {
                return item['datas']?.toString().trim() ?? '';
              }
              return item.toString().trim();
            })
            .where((s) =>
                s.isNotEmpty &&
                s.toLowerCase() != 'null' &&
                s.toLowerCase() != 'false')
            .toList();
      }
      if (v is Map && v.containsKey('datas')) {
        return [v['datas']?.toString().trim() ?? ''];
      }
      return [v.toString().trim()];
    }

    final beforeList = _safeUrlList(result?.imageBeforeMaintenance);
    final afterList = _safeUrlList(result?.imageAfterMaintenance);

    if (beforeList.isEmpty && afterList.isEmpty) {
      return Center(
        child: Text(
          'Chưa có hình ảnh / video',
          style: TextStyles.bodyText.copyWith(color: const Color(0xFF6B7280)),
        ),
      );
    }

    return Row(
      children: [
        Expanded(child: _mediaBox(title: 'Trước bảo trì', urls: beforeList)),
        const SizedBox(width: 10),
        Expanded(child: _mediaBox(title: 'Sau bảo trì', urls: afterList)),
      ],
    );
  }

  Widget _mediaBox({required String title, required List<String> urls}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: TextStyles.caption2
                      .copyWith(fontWeight: FontWeight.w600, fontSize: 11)),
              if (urls.length > 1)
                Text('${urls.length} ảnh',
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: urls.isEmpty
                ? Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text('Chưa có',
                        style: TextStyles.caption2
                            .copyWith(color: const Color(0xFF6B7280))),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: urls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width:
                            130, // Chiều rộng cố định cho mỗi ảnh trong list ngang
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildImage(urls[index]),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    // Chuyển danh sách String thành danh sách ImageUrl cho Dialog
                                    final imageUrls = urls
                                        .map((u) => ImageUrl(url: u))
                                        .toList();
                                    ImagePreviewDialog.show(
                                      context,
                                      currentIndex: index,
                                      imageUrls: imageUrls,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String url) {
    if (url.isEmpty) return _errorWidget();

    // Cần kiểm tra base64 kỹ hơn vì format JPEG base64 thường bắt đầu bằng /9j/
    // vốn dễ bị nhầm với đường dẫn tuyệt đối (startsWith('/'))
    final String trimmedUrl = url.trim();
    final bool isBase64 = trimmedUrl.length > 200 ||
        trimmedUrl.startsWith('/9j/') ||
        trimmedUrl.startsWith('iVBORw') ||
        trimmedUrl.startsWith('data:image');

    if (isBase64) {
      try {
        final cleanBase64 =
            trimmedUrl.contains(',') ? trimmedUrl.split(',').last : trimmedUrl;
        return Image.memory(
          base64Decode(cleanBase64.trim()),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _errorWidget(),
        );
      } catch (e) {
        return _errorWidget();
      }
    }

    if (trimmedUrl.startsWith('http')) {
      return Image.network(
        trimmedUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _errorWidget(),
      );
    } else if (trimmedUrl.startsWith('/')) {
      return Image.network(
        '${AppConstants.baseImageUrl}${trimmedUrl.replaceFirst(RegExp(r'^/'), '')}',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _errorWidget(),
      );
    } else {
      return _errorWidget();
    }
  }

  Widget _errorWidget() {
    return Container(
      color: const Color(0xFFF3F4F6),
      alignment: Alignment.center,
      child: Text('Không tải được',
          style: TextStyles.caption2.copyWith(color: const Color(0xFF6B7280))),
    );
  }
}
