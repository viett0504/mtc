import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/models/work_management/detail_task_model.dart';
import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/update_task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/update_task_response_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/presentation/work_management/detail_work_management/detail_my_work_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeApiService extends Fake implements ApiService {
  bool getDetailTaskCalled = false;
  bool updateTaskCalled = false;

  @override
  Future<Map<String, dynamic>> getDetailTask(int projectId, int taskId, int systemRegistryId) async {
    getDetailTaskCalled = true;
    return {
      'detail_task': [
        {
          'id': 1,
          'name': 'Detail Task 1',
          'project_id': 1,
          'active': true,
          'stage_id': {'id': 1, 'name': 'Status 1'}
        }
      ]
    };
  }

  @override
  Future<ResponseData<UpdateTaskResultModel>> updateTask(UpdateTaskRequestModel model) async {
    updateTaskCalled = true;
    return ResponseData(UpdateTaskResultModel(
      status: 'success',
      message: 'Updated successfully',
    ));
  }
}

// ==================== TEST SUITE ====================

void main() {
  late DetailWorkController controller;
  late FakeApiService fakeApi;
  late ProjectTaskRequestModel requestModel;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeApi = FakeApiService();

    if (Injection.locator.isRegistered<ApiService>()) {
      Injection.locator.unregister<ApiService>();
    }
    Injection.locator.registerSingleton<ApiService>(fakeApi);

    requestModel = ProjectTaskRequestModel(projectId: 1, taskId: 1, systemRegistryId: 1);
    controller = Get.put(DetailWorkController(requestModel: requestModel));
  });

  tearDown(() {
    Get.reset();
  });

  group('DetailWorkController - Logic', () {
    test('fetchDetailTask updates detailTask', () async {
      await controller.fetchDetailTask();
      
      expect(fakeApi.getDetailTaskCalled, isTrue);
      expect(controller.detailTask.value?.id, 1);
      expect(controller.detailTask.value?.name, 'Detail Task 1');
    });

    test('updateTask calls API correctly', () async {
      await controller.fetchDetailTask();
      await controller.updateTask();
      expect(fakeApi.updateTaskCalled, isTrue);
    });
  });
}
