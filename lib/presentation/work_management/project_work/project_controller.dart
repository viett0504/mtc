import 'package:base_getx/core/models/work_management/project_model.dart';
import 'package:base_getx/core/repository/project_repo.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ProjectWorkController extends GetxController {
  static ProjectWorkController get call => Get.find();

  ProjectRepository get _projectRepository => ProjectRepository.call;

  final RxList<ProjectModel> projects = <ProjectModel>[].obs;
  final RxBool isLoading = false.obs;
  final _listController = RefreshController();

  RefreshController get listController => _listController;

  Future<void> getListWork({bool isRefresh = false}) async {
    if (isRefresh) {
      projects.clear();
    }
    try {
      isLoading.value = true;

      final response = await _projectRepository.listProjectWork();

      projects.value = response;
      listController.refreshCompleted();
      listController.loadComplete();
    } finally {
      isLoading.value = false;
    }
  }
}
