import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/purchase/department_response.dart';
import 'package:base_getx/core/models/purchase/purchase_request_list_model.dart';
import 'package:base_getx/core/repository/purchase_repo.dart';
import 'package:base_getx/presentation/purchase_request/purchase_request_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakePurchaseRepository extends Fake implements PurchaseRepository {
  bool listDepartmentCalled = false;
  bool listMyPurchaseCalled = false;
  
  @override
  Future<List<Department>> listDepartment({int page = 1, int size = 20}) async {
    listDepartmentCalled = true;
    return [Department(id: 1, name: 'Dept 1')];
  }

  @override
  Future<List<PurchaseRequestModel>> listMyPurchase({
    int page = 1,
    int size = 20,
    String? status,
    int? departmentId,
  }) async {
    listMyPurchaseCalled = true;
    return [PurchaseRequestModel(id: 1, name: 'Purchase 1')];
  }

  @override
  Future<List<PurchaseRequestModel>> listPurchase({
    int page = 1,
    int size = 20,
    String? status,
    int? departmentId,
  }) async {
    return [PurchaseRequestModel(id: 1, name: 'Purchase 1')];
  }
}

// ==================== TEST SUITE ====================

void main() {
  late PurchaseRequestController controller;
  late FakePurchaseRepository fakeRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeRepo = FakePurchaseRepository();

    if (Injection.locator.isRegistered<PurchaseRepository>()) {
      Injection.locator.unregister<PurchaseRepository>();
    }
    Injection.locator.registerSingleton<PurchaseRepository>(fakeRepo);

    controller = Get.put(PurchaseRequestController());
  });

  tearDown(() {
    Get.reset();
  });

  group('PurchaseRequestController - Logic', () {
    test('onInit calls getListDepartment', () async {
      expect(fakeRepo.listDepartmentCalled, isTrue);
      expect(controller.lstDepartment.length, 1);
      expect(controller.departmentMap.containsKey('1'), isTrue);
    });

    test('getListMyPurchase updates filteredModels', () async {
      await controller.getListMyPurchase(isRefresh: true);
      expect(fakeRepo.listMyPurchaseCalled, isTrue);
      expect(controller.filteredModels.length, 1);
      expect(controller.filteredModels.first.name, 'Purchase 1');
    });

    test('selectStatus and selectDepartment updates state', () {
      controller.selectStatus('pending');
      controller.selectDepartment('Dept 1');
      expect(controller.selectedStatus.value, 'pending');
      expect(controller.selectedDepartment.value, 'Dept 1');
    });
  });
}
