import 'package:base_getx/core/models/work_management/filter_model.dart';
import 'package:base_getx/core/models/work_management/project_filtter_model.dart';
import 'package:base_getx/core/models/work_management/task_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/repository/project_repo.dart';
import 'package:base_getx/presentation/work_management/my_work/view/filtter_view.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';

class TaskController extends GetxController {
  static TaskController get call => Get.find();

  ProjectRepository get _projectRepository => ProjectRepository.call;

  final _dateTime = Rx<DateTime>(DateTime.now());

  DateTime get dateTime => _dateTime.value;

  void setDateTime(DateTime dateTime) => _dateTime.value = dateTime;

  final _startDate = Rx<DateTime>(
    DateTime.now().subtract(const Duration(days: 1)).copyWith(hour: 0, minute: 0, second: 0),
  );

  DateTime get startDate => _startDate.value;

  void setStartDate(DateTime date) => _startDate.value = date.copyWith(hour: 0, minute: 0, second: 0);

  final _endDate = Rx<DateTime>(DateTime.now().copyWith(hour: 23, minute: 59, second: 59));

  DateTime get endDate => _endDate.value;

  void setEndDate(DateTime date) => _endDate.value = date.copyWith(hour: 23, minute: 59, second: 59);

  final _stateFilter = FilterEnum.all.obs;

  FilterEnum get stateFilter => _stateFilter.value;
  var isActiveFilter = false.obs;

  void setFilterEnum(FilterEnum stateFilter) => _stateFilter.value = stateFilter;
  var tasks = <TaskModel>[].obs;
  var filterTask = ProjectFilterModel(mucDoSelection: []).obs;
  final _listController = RefreshController();
  int _currentPage = 1;
  final int _pageSize = 20;

  bool _hasMore = true;

  RefreshController get listController => _listController;

  void filterTaskWork(ProjectTaskRequestModel? model) async {
    var filterModel = model;
    final result = await Get.bottomSheet(
      FilterBottomSheet(filterModel: filterTask.value),
      isScrollControlled: false,
    );

    if (result != null) {
      isActiveFilter.value = true;
      final DateTime start = result['startDate'];
      final DateTime end = result['endDate'];
      final String? priorityKey = result['priority'];
      final String? status = result['status'];

      // Update các giá trị để dùng lại nếu cần
      setStartDate(start);
      setEndDate(end);
      var reqFilterModel = filterModel?.copyWith(
        dateFrom: startDate.toString().fromDateString(),
        dateTo: endDate.toString().fromDateString(),
        mucDo: priorityKey,
      );
      // Gọi API
      await getListTaskWork(model: reqFilterModel, isRefresh: true);
    }
  }

  Future<void> getListTaskWork({
    ProjectTaskRequestModel? model,
    bool isRefresh = false,
  }) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
      tasks.clear();
    }

    if (!_hasMore) {
      listController.loadNoData();
      return;
    }

    _showLoading(mask: true);

    try {
      var requestModel = model;
      var data = requestModel?.copyWith(
        page: _currentPage,
        pageSize: _pageSize,
      );
      final response = await _projectRepository.listTaskInProject(model: requestModel);

      final newTasks = response?.tasks ?? [];
      final filteredTasks = newTasks.where((task) {
        final idValid = task.id.toString().isNotEmpty;
        final nameValid = task.name.toString().isNotEmpty;
        return idValid && nameValid;
      }).toList();

      if (isRefresh) {
        tasks.assignAll(filteredTasks);
      } else {
        tasks.addAll(filteredTasks);
      }

      filterTask.value = response?.project ?? ProjectFilterModel(mucDoSelection: []);

      if (newTasks.length < _pageSize) {
        _hasMore = false;
        listController.loadNoData();
      } else {
        _currentPage++;
        listController.loadComplete();
      }

      if (isRefresh) {
        listController.refreshCompleted();
      }
    } catch (e) {
      listController.loadFailed();
      listController.refreshFailed();
    } finally {
      _dismissLoading();
    }
  }

  void _showLoading({bool mask = false}) {
    if (!Get.testMode) {
      EasyLoading.show(
        maskType: mask ? EasyLoadingMaskType.black : EasyLoadingMaskType.none,
        dismissOnTap: false,
      );
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }
}
