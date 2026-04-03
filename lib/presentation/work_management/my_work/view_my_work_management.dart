import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/presentation/work_management/my_work/task_controller.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/presentation/work_management/view/filtter_selection.dart';
import 'package:base_getx/presentation/work_management/view/task_item_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ViewMyWorkManagementPage extends StatefulWidget {
  final ProjectTaskRequestModel? projectTaskRequestModel;

  const ViewMyWorkManagementPage({
    super.key,
    required this.projectTaskRequestModel,
  });

  @override
  State<ViewMyWorkManagementPage> createState() => _ViewMyWorkManagementState();
}

class _ViewMyWorkManagementState extends State<ViewMyWorkManagementPage> {
  late final TaskController _controller;

  @override
  void initState() {
    _controller = TaskController();
    if (Get.isRegistered<TaskController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getListTaskWork(model: widget.projectTaskRequestModel);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: CustomAppBar(
        widget.projectTaskRequestModel?.followWork?.getDescription(
              title: widget.projectTaskRequestModel?.projectName ?? '',
              user: widget.projectTaskRequestModel?.namePersonal ?? '',
            ) ??
            '',
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Obx(
              () => FilterSection(
                label: 'Chưa áp dụng',
                total: _controller.tasks.length,
                isActive: _controller.isActiveFilter.value,
                onClear: () {
                  // Reset bộ lọc
                  _controller.isActiveFilter.value = false;
                  _controller.getListTaskWork(
                    model: widget.projectTaskRequestModel,
                    isRefresh: true,
                  );
                },
                onTap: () async {
                  _controller.filterTaskWork(widget.projectTaskRequestModel);
                },
              ),
            ),
            const SizedBox(
              height: 8,
            ),
            Obx(
              () => Expanded(
                child: SmartRefresher(
                  controller: _controller.listController,
                  enablePullUp: true,
                  header: const WaterDropHeader(),
                  onRefresh: () {
                    _controller.getListTaskWork(
                      model: widget.projectTaskRequestModel,
                      isRefresh: true,
                    );
                  },
                  onLoading: () {
                    _controller.getListTaskWork(
                      model: widget.projectTaskRequestModel,
                      isRefresh: false,
                    );
                  },
                  child: ListView.builder(
                    itemCount: _controller.tasks.length,
                    itemBuilder: (context, index) {
                      final task = _controller.tasks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: InkWell(
                          onTap: () {
                            final updatedModel = widget.projectTaskRequestModel?.copyWith(
                              taskId: task.id,
                              projectId: task.projectModel?.id ?? -1,
                              projectName: task.projectModel?.title,
                              status: task.projectModel?.status ?? [],
                              systemRegistryId: ((task.systemRegistryId ?? -1) > 0)
                                  ? task.systemRegistryId
                                  : widget.projectTaskRequestModel?.systemRegistryId ?? 0,
                            );
                            Get.toNamed(
                              Routes.detailMyWorkManagement,
                              arguments: updatedModel,
                            );
                          },
                          child: TaskItem(
                            icons: Assets.images.icons.icTask.path,
                            title: task.name,
                            status: task.stage?.name ?? '',
                            statusColor: const Color(0xFFDEA500),
                            iconColor: const Color(0xFFB55B5B),
                            projectName: task.projectModel?.title ?? '',
                            deadline: task.dateDeadline ?? '',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (widget.projectTaskRequestModel?.isMytask ?? true)
          ? const SizedBox()
          : Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    offset: Offset(0, -0.5), // bóng phía trên
                    blurRadius: 4,
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: ButtonWidget(
                title: 'Thêm công việc',
                isActive: true,
                onPress: () async {
                  await Get.toNamed(
                    Routes.createMyWorkPage,
                    arguments: {
                      'model': widget.projectTaskRequestModel,
                    },
                  );
                  _controller.getListTaskWork(
                    model: widget.projectTaskRequestModel,
                  );
                },
              ),
            ),
    );
  }
}
