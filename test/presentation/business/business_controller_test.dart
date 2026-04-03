import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/core/models/business/business_v2/detail_business_model.dart';
import 'package:base_getx/core/models/business/business_v2/employee_model.dart';
import 'package:base_getx/core/models/business/business_v2/holiday_status_model.dart';
import 'package:base_getx/core/models/business/business_v2/list_data_common.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/repository/business_repo.dart';
import 'package:base_getx/presentation/business/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

// ==================== FAKES ====================

class FakeBusinessRepository extends Fake implements BusinessRepository {
  bool getMyListCalled = false;
  bool approveCalled = false;
  bool refuseCalled = false;
  bool cancelCalled = false;
  
  @override
  Future<ListDataCommon<BusinessModel>> getMyBusinessTripRequests(
    BusinessType type, {
    String? startDate,
    String? endDate,
    bool? isWorkFromHome = false,
    int page = 1,
    int size = 10,
  }) async {
    getMyListCalled = true;
    return ListDataCommon<BusinessModel>(
      results: [
        BusinessModel(
          id: 1,
          name: 'BT001',
          state: 'validate',
          employee: Employee(id: 1, name: 'Emp'),
          holidayStatus: HolidayStatus(id: 1, name: 'Type'),
          dateFrom: '2024-01-01',
          dateTo: '2024-01-02',
          description: 'Test',
        )
      ],
    );
  }

  @override
  Future<ResponseData<dynamic>> approveBusiness(int id) async {
    approveCalled = true;
    return ResponseData('ok');
  }

  @override
  Future<ResponseData<dynamic>> refuseBusiness(int id, String reason) async {
    refuseCalled = true;
    return ResponseData('ok');
  }

  @override
  Future<ResponseData<dynamic>> cancelBusiness(int id, String reason) async {
    cancelCalled = true;
    return ResponseData('ok');
  }

  @override
  Future<LeaveDetailResponse> getBusinessDetail(dynamic id) async {
    return LeaveDetailResponse(
      data: LeaveDetailData(
        id: id is int ? id : 1,
        name: 'BT001',
        employee: Employee(id: 1, name: 'Emp'),
        holidayStatus: IdNameModel(id: 1, name: 'Type'),
        dateFrom: '2024-01-01',
        dateTo: '2024-01-02',
        state: 'validate',
        description: 'Test',
      ),
    );
  }
}

// ==================== TEST SUITE ====================

void main() {
  late BusinessController controller;
  late FakeBusinessRepository fakeRepo;

  setUpAll(() async {
    Get.testMode = true;
    await initializeDateFormatting('en', null);
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;
    fakeRepo = FakeBusinessRepository();

    if (Injection.locator.isRegistered<BusinessRepository>()) {
      Injection.locator.unregister<BusinessRepository>();
    }
    Injection.locator.registerSingleton<BusinessRepository>(fakeRepo);

    controller = Get.put(BusinessController());
  });

  tearDown(() {
    Get.reset();
  });

  group('BusinessController - Logic', () {
    test('calculateTime should return correct strings', () {
      // Same day, minutes
      expect(
        controller.calculateTime(
          DateTime(2024, 1, 1, 8, 0),
          DateTime(2024, 1, 1, 8, 30),
        ),
        '30 phút',
      );

      // Same day, hours
      expect(
        controller.calculateTime(
          DateTime(2024, 1, 1, 8, 0),
          DateTime(2024, 1, 1, 10, 15),
        ),
        '2h 15 phút',
      );

      // Multiple days
      expect(
        controller.calculateTime(
          DateTime(2024, 1, 1),
          DateTime(2024, 1, 3),
        ),
        '3 ngày', // Logic: difference + 1
      );
    });

    test('getBusinessList should update list Correctly', () async {
      controller.getBusinessList(true, isRefresh: true);
      await Future.delayed(Duration.zero);

      expect(fakeRepo.getMyListCalled, isTrue);
      expect(controller.businessList.length, 1);
      expect(controller.businessList[0].id, 1);
    });

    test('approveBusiness should trigger repo and return true', () async {
      controller.setBusinessDetail(LeaveDetailData(id: 1, state: 'pending'));
      final result = await controller.approveBusiness();
      
      expect(fakeRepo.approveCalled, isTrue);
      expect(result, isTrue);
    });

    test('refuseBusiness should trigger repo and return true', () async {
      controller.setBusinessDetail(LeaveDetailData(id: 1, state: 'pending'));
      final result = await controller.refuseBusiness('too far');
      
      expect(fakeRepo.refuseCalled, isTrue);
      expect(result, isTrue);
    });

    test('isVisibleBottomButton should handle states correctly', () {
      controller.setBusinessDetail(null);
      expect(controller.isVisibleBottomButton, isFalse);

      controller.setBusinessDetail(LeaveDetailData(id: 1, state: 'pending'));
      expect(controller.isVisibleBottomButton, isTrue);

      controller.setBusinessDetail(LeaveDetailData(id: 1, state: 'validate')); // confirm
      expect(controller.isVisibleBottomButton, isFalse);

      controller.setBusinessDetail(LeaveDetailData(id: 1, state: 'refuse'));
      expect(controller.isVisibleBottomButton, isFalse);
    });
   group('BusinessController - Detail', () {
      test('getBusinessDetail should set detail data', () async {
        await controller.getBusinessDetail(123);
        expect(controller.businessDetail?.id, 123);
        expect(controller.businessDetail?.name, 'BT001');
      });

      test('disposeDetail should clear data', () {
        controller.setBusinessDetail(LeaveDetailData(id: 1, state: 'pending'));
        controller.disposeDetail();
        expect(controller.businessDetail, isNull);
      });
    });
  });
}
