import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/work_management/project_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/presentation/work_management/project_work/project_controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key});

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  late final ProjectWorkController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ProjectWorkController();
    if (Get.isRegistered<ProjectWorkController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getListWork();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: CustomAppBar('Dự án'),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_controller.projects.isEmpty) {
          return const Center(child: Text('Không có dữ liệu dự án'));
        }
        return SmartRefresher(
          controller: _controller.listController,
          enablePullUp: false,
          header: const WaterDropHeader(),
          onRefresh: () {
            _controller.getListWork(isRefresh: true);
          },
          onLoading: () {
            _controller.getListWork();
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _controller.projects.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final project = _controller.projects[index];
              return ProjectItem(projectModel: project);
            },
          ),
        );
      }),
    );
  }
}

class ProjectItem extends StatelessWidget {
  final ProjectModel projectModel;

  const ProjectItem({super.key, required this.projectModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        ProjectTaskRequestModel request = ProjectTaskRequestModel(
          projectName: projectModel.title,
          projectId: projectModel.id,
          status: projectModel.status ?? [],
          isMytask: false,
          followWork: FollowWork.fromTaskList, // đi từ danh sách công việc
          systemRegistryId: projectModel.systemRegistryId,
        );
        Get.toNamed(
          Routes.myWorkManagement,
          arguments: request,
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEC),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(10),
              child: SvgPicture.asset(Assets.images.icons.icProject.path),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    projectModel.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF1E1E1E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Tổng số công việc: ${projectModel.taskCount}",
                    style: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF933636), size: 16),
          ],
        ),
      ),
    );
  }
}
