import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/work_management/project_filtter_model.dart';
import 'package:base_getx/core/models/work_management/project_with_tasks_model.dart';
import 'package:base_getx/core/models/work_management/task_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/repository/project_repo.dart';
import 'package:base_getx/presentation/work_management/my_work/task_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeProjectRepository extends Fake implements ProjectRepository {
  bool listTaskInProjectCalled = false;
  
  @override
  Future<ProjectWithTasksModel?> listTaskInProject({
    ProjectTaskRequestModel? model,
    int page = 1,
    int size = 20,
  }) async {
    listTaskInProjectCalled = true;
    return ProjectWithTasksModel(
      tasks: [
        TaskModel(id: 1, name: 'Task 1', systemRegistryId: 1, host: 'localhost'),
      ],
      project: ProjectFilterModel(mucDoSelection: []),
    );
  }
}

// ==================== TEST SUITE ====================

void main() {
  late TaskController controller;
  late FakeProjectRepository fakeRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeRepo = FakeProjectRepository();

    if (Injection.locator.isRegistered<ProjectRepository>()) {
      Injection.locator.unregister<ProjectRepository>();
    }
    Injection.locator.registerSingleton<ProjectRepository>(fakeRepo);

    controller = Get.put(TaskController());
  });

  tearDown(() {
    Get.reset();
  });

  group('TaskController - Logic', () {
    test('getListTaskWork updates tasks and filterTask', () async {
      await controller.getListTaskWork(isRefresh: true);
      expect(fakeRepo.listTaskInProjectCalled, isTrue);
      expect(controller.tasks.length, 1);
      expect(controller.tasks.first.name, 'Task 1');
    });

    test('setStartDate and setEndDate update state', () {
      final now = DateTime.now();
      controller.setStartDate(now);
      controller.setEndDate(now);
      expect(controller.startDate.year, now.year);
      expect(controller.endDate.year, now.year);
    });
  });
}
