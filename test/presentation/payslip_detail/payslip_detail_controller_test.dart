import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/payslip/payslip_detail/payslip.dart';
import 'package:base_getx/core/repository/payslip_repo.dart';
import 'package:base_getx/presentation/payslip_detail/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakePayslipRepository extends Fake implements PayslipRepository {
  bool getDetailPayslipsCalled = false;

  @override
  Future<PayslipDetail> getDetailPayslips(int idDetail, {int page = 1, int size = 20}) async {
    getDetailPayslipsCalled = true;
    return PayslipDetail(
      id: 1,
      name: 'Detail Test',
      dateFrom: '2024-01-01',
      dateTo: '2024-01-31',
      workedDays: 20,
      workedHours: 160,
      dutyWorkingDays: 22,
      dutyWorkingHours: 176,
      lineIds: [],
    );
  }
}

// ==================== TEST SUITE ====================

void main() {
  late PayslipDetailController controller;
  late FakePayslipRepository fakeRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeRepo = FakePayslipRepository();

    if (Injection.locator.isRegistered<PayslipRepository>()) {
      Injection.locator.unregister<PayslipRepository>();
    }
    Injection.locator.registerSingleton<PayslipRepository>(fakeRepo);

    controller = Get.put(PayslipDetailController());
  });

  tearDown(() {
    Get.reset();
  });

  group('PayslipDetailController - Logic', () {
    test('getPaySlip updates payslipDetail', () async {
      await controller.getPaySlip(1, refresh: true);
      expect(fakeRepo.getDetailPayslipsCalled, isTrue);
      expect(controller.payslipDetail.value?.id, 1);
      expect(controller.payslipDetail.value?.name, 'Detail Test');
    });

    test('setDateTime updates dateTime', () {
      final now = DateTime.now();
      controller.setDateTime(now);
      expect(controller.dateTime, now);
    });
  });
}
