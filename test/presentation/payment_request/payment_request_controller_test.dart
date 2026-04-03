import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/payment_request/payment_request_model.dart';
import 'package:base_getx/core/models/payment_request/payment_request_detail_model.dart';
import 'package:base_getx/core/repository/payment_request_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/payment_request/list_request/list_request_controller.dart';
import 'package:base_getx/presentation/payment_request/detail_request/detail_request_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakePaymentRequestRepository extends Fake implements PaymentRequestRepository {
  bool fetchCompanyRawCalled = false;
  bool listPaymentCalled = false;
  bool multipleApprovedCalled = false;
  bool fetchDetailCalled = false;
  bool actionRefusePaymentCalled = false;
  bool approvePaymentCalled = false;

  @override
  Future<List<Map<String, dynamic>>> fetchCompanyRaw({String? company}) async {
    fetchCompanyRawCalled = true;
    return [
      {'code': 'COMP1', 'name': 'Company 1'}
    ];
  }

  @override
  Future<PaymentRequestModel?> listPayment({
    bool? isMyRequest,
    dynamic searchFilters,
    int page = 1,
    int size = 10,
    String? company,
    String? state,
    String? fromDate,
    String? toDate,
  }) async {
    listPaymentCalled = true;
    return PaymentRequestModel(
      total: 1,
      page: 1,
      pagesize: 10,
      fromDate: DateTime.now(),
      toDate: DateTime.now(),
      paymentRequests: [
        PaymentRequestElement(
          id: 1,
          name: 'PR 1',
          paymentRequest: PaymentRequest(id: 1, name: 'PR 1'),
          totalPaymentProposed: 1000,
          requestDate: DateTime.now(),
          paymentDate: DateTime.now(),
          messageApprovalActivity: '',
          partner: Partner(id: 1, name: 'Partner 1'),
          note: '',
          state: PaymentState(key: 'approving', value: 'Chờ duyệt'),
          company: Company(id: 1, name: 'Company 1'),
          systemRegistryId: 10,
        ),
      ],
    );
  }

  @override
  Future<bool> multipleApproved({
    required List<Map<String, dynamic>> paymentRequests,
    String? modelName,
    String? actionName,
    String? reason,
  }) async {
    multipleApprovedCalled = true;
    return true;
  }

  @override
  Future<PaymentRequestDetailModel?> fetchDetail({int? approverId, int? id, int? systemRegistryId}) async {
    fetchDetailCalled = true;
    return PaymentRequestDetailModel(
      paymentRequestsDetails: [
        PaymentRequestsDetail(
          uid: [1],
          id: 1,
          name: 'PR 1',
          totalPaymentProposed: 1000,
          partnerId: Id(id: 1, name: 'Partner 1'),
          currencyId: Id(id: 1, name: 'VND'),
          requestDate: DateTime.now(),
          paymentDate: DateTime.now(),
          state: PaymentMethod(key: 'approving', value: 'Chờ duyệt'),
          paymentType: PaymentMethod(key: 'type', value: 'Type'),
          paymentMethod: PaymentMethod(key: 'method', value: 'Method'),
          accountMoves: [],
          total: Total(totalAmount: 1000, totalPaid: 0, totalPaymentProposed: 1000),
          file: [],
          paymentApproved: [],
          messageIds: [],
          systemRegistryId: 10,
          host: '',
          modelName: 'hr.payment.request',
          externalCode: [],
          employeeId: 1,
          action: [],
          note: '',
          userRequest: Department(id: 1, name: 'User'),
          department: Department(id: 1, name: 'Dept'),
        ),
      ],
    );
  }

  @override
  Future<Map<String, dynamic>> actionRefusePayment({
    required int paymentRequestId,
    required int systemRegisterId,
    required int companyId,
    String? reason,
  }) async {
    actionRefusePaymentCalled = true;
    return {
      'result': {
        'status': 'success',
        'message': 'Refused successfully',
      }
    };
  }

  @override
  Future<bool> approvePayment({
    required int paymentRequestId,
    required String modelName,
    required String actionName,
    required int systemRegistryId,
    required int companyId,
    String? reason,
  }) async {
    approvePaymentCalled = true;
    return true;
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  String get userLogin => '{"uid": 1}';
}

// ==================== TEST SUITE ====================

void main() {
  late PaymentRequestController listController;
  late PaymentRequestDetailController detailController;
  late FakePaymentRequestRepository fakeRepo;
  late FakeUserRepository fakeUserRepo;

  setUp(() async {
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    fakeRepo = FakePaymentRequestRepository();
    fakeUserRepo = FakeUserRepository();

    Injection.locator.registerSingleton<PaymentRequestRepository>(fakeRepo);
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    listController = Get.put(PaymentRequestController());
    detailController = Get.put(PaymentRequestDetailController(repository: fakeRepo));
  });

  tearDown(() {
    Get.delete<PaymentRequestController>();
    Get.delete<PaymentRequestDetailController>();
  });

  group('PaymentRequestController (List) - Logic', () {
    test('init should fetch filters and requests', () async {
      await listController.init(true);
      
      expect(fakeRepo.fetchCompanyRawCalled, isTrue);
      expect(fakeRepo.listPaymentCalled, isTrue);
      expect(listController.models.length, 1);
      expect(listController.isInitialLoading.value, isFalse);
    });

    test('getListRequest updates models correctly', () async {
      await listController.init(true);
      await listController.getListRequest(page: 1);
      
      expect(fakeRepo.listPaymentCalled, isTrue);
      expect(listController.models.length, 1);
      expect(listController.models[0].id, 1);
    });

    test('multiplePaymentApproved triggers repository', () async {
      await listController.init(true);
      await listController.getListRequest(page: 1);
      listController.toggleSelect(listController.models[0]);
      
      await listController.multiplePaymentApproved();
      
      expect(fakeRepo.multipleApprovedCalled, isTrue);
    });
  });

  group('PaymentRequestDetailController (Detail) - Logic', () {
    test('fetchPaymentRequestDetail updates model correctly', () async {
      await detailController.fetchPaymentRequestDetail(id: 1);
      
      expect(fakeRepo.fetchDetailCalled, isTrue);
      expect(detailController.paymentRequestDetail.value, isNotNull);
      expect(detailController.paymentRequestDetail.value?.paymentRequestsDetails?.length, 1);
    });

    test('paymentApprove triggers repository', () async {
      await detailController.fetchPaymentRequestDetail(id: 1);
      await detailController.paymentApprove(1, 1, 'action_approve', 1);
      
      expect(fakeRepo.approvePaymentCalled, isTrue);
    });

    test('rejectPaymentApprove triggers repository', () async {
      await detailController.fetchPaymentRequestDetail(id: 1);
      await detailController.rejectPaymentApprove(1, 1, reason: 'Test');
      
      expect(fakeRepo.actionRefusePaymentCalled, isTrue);
    });
  });
}
