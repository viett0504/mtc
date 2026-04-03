import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/purchase/purchase_detail_model.dart';
import 'package:base_getx/core/repository/purchase_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/purchase_request/purchase_detail_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakePurchaseRepository extends Fake implements PurchaseRepository {
  bool detailPurchaseCalled = false;
  bool cancelRequestCalled = false;
  bool rejectRequestCalled = false;
  bool acceptRequestCalled = false;

  @override
  Future<PurchaseRequestDetail> detailPurchase(int id) async {
    detailPurchaseCalled = true;
    return PurchaseRequestDetail(
      id: 1,
      name: 'Detail 1',
      requestStatus: 'pending',
      approvers: [
        Approver(id: 1, user: SimpleUser(id: 1, externalCode: 'USER01'), status: 'pending'),
      ],
    );
  }

  @override
  Future<dynamic> cancelRequest(int id, String? reason) async {
    cancelRequestCalled = true;
    return {
      'result': {'code': 200}
    };
  }

  @override
  Future<dynamic> rejectRequest(int id, String? reason) async {
    rejectRequestCalled = true;
    return {
      'result': {'code': 200}
    };
  }

  @override
  Future<dynamic> acceptRequest(int id) async {
    acceptRequestCalled = true;
    return {
      'result': {'code': 200}
    };
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  String get userLogin => '{"external_code": "USER01"}';
}

// ==================== TEST SUITE ====================

void main() {
  late PurchaseDetailController controller;
  late FakePurchaseRepository fakePurchaseRepo;
  late FakeUserRepository fakeUserRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakePurchaseRepo = FakePurchaseRepository();
    fakeUserRepo = FakeUserRepository();

    if (Injection.locator.isRegistered<PurchaseRepository>()) {
      Injection.locator.unregister<PurchaseRepository>();
    }
    Injection.locator.registerSingleton<PurchaseRepository>(fakePurchaseRepo);

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(PurchaseDetailController());
  });

  tearDown(() {
    Get.reset();
  });

  group('PurchaseDetailController - Logic', () {
    test('getDetailPurchase updates detailModel', () async {
      await controller.getDetailPurchase(1);
      expect(fakePurchaseRepo.detailPurchaseCalled, isTrue);
      expect(controller.detailModel.value?.id, 1);
    });

    test('getExternalCode updates externalCode', () {
      controller.getExternalCode();
      expect(controller.externalCode.value, 'USER01');
    });

    test('approveRequestPurchase calls API and refreshes', () async {
      await controller.getDetailPurchase(1);
      fakePurchaseRepo.detailPurchaseCalled = false; // Reset for refresh check

      await controller.approveRequestPurchase();
      expect(fakePurchaseRepo.acceptRequestCalled, isTrue);
      expect(fakePurchaseRepo.detailPurchaseCalled, isTrue);
    });
  });
}
