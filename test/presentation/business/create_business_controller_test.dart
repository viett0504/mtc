import 'package:base_getx/core/models/approver/approver_model.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_category.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_type.dart';
import 'package:base_getx/core/models/business/business_v2/list_data_common.dart';
import 'package:base_getx/core/models/business/business_v2/location_model.dart';
import 'package:base_getx/core/models/business/business_v2/transport_model.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/repository/business_repo.dart';
import 'package:base_getx/presentation/business/create/create_job_controller.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

// ════════════════════════════════════════════════════════════════
//  FAKE REPOSITORY
//  Dùng Fake thay vì Mock để kiểm soát từng method rõ ràng hơn.
//  Không cần thư viện mockito/mocktail.
// ════════════════════════════════════════════════════════════════

class FakeBusinessRepository extends Fake implements BusinessRepository {
  // ── call tracking ──────────────────────────────────────────────
  bool getTypesCalled = false;
  bool fetchLocationsCalled = false;
  bool fetchTransportsCalled = false;
  bool getApproverCalled = false;
  bool createRawCalled = false;
  Map<String, dynamic>? lastRawParams;

  // ── error simulation flags ─────────────────────────────────────
  bool shouldFailCreateRaw = false;
  bool shouldReturnNullApprover = false;

  // ── stub data ─────────────────────────────────────────────────
  @override
  Future<ListDataCommon<BusinessTripCategory>> getBusinessTripTypes() async {
    getTypesCalled = true;
    return ListDataCommon<BusinessTripCategory>(
      results: [
        BusinessTripCategory(
          id: 10,
          name: 'Category A',
          isBusinessTrip: true,
          isTraining: false,
          isWfh: false,
          businessTripTypeIds: [
            BusinessTripType(id: 11, name: 'Type 1.1'),
            BusinessTripType(id: 12, name: 'Type 1.2'),
          ],
        ),
        BusinessTripCategory(
          id: 20,
          name: 'WFH Category',
          isBusinessTrip: false,
          isTraining: false,
          isWfh: true,
          businessTripTypeIds: [
            BusinessTripType(id: 21, name: 'WFH Type'),
          ],
        ),
      ],
    );
  }

  @override
  Future<ListDataCommon<LocationModel>> fetchLocations() async {
    fetchLocationsCalled = true;
    return ListDataCommon<LocationModel>(
      results: [
        LocationModel(id: 1, name: 'Hà Nội', loaiTinhCong: '1'),
        LocationModel(id: 2, name: 'TP.HCM', loaiTinhCong: '1'),
      ],
    );
  }

  @override
  Future<ListDataCommon<TransportModel>> fetchTransports() async {
    fetchTransportsCalled = true;
    return ListDataCommon<TransportModel>(
      results: [
        TransportModel(name: 'Ô tô', tag: 'car'),
        TransportModel(name: 'Máy bay', tag: 'plane'),
      ],
    );
  }

  @override
  Future<ResponseData<dynamic>> getApprover(
    int typeID,
    DateTime dateFrom,
    DateTime dateTo,
  ) async {
    getApproverCalled = true;
    if (shouldReturnNullApprover) {
      return ResponseData({'error': null}); // result == null path
    }
    return ResponseData({
      'approver_ids': [
        {
          'user_id': {'id': 1, 'name': 'Nguyễn Văn A'},
          'state': 'pending',
        }
      ],
      'time_displays': '8 giờ',
    });
  }

  @override
  Future<dynamic> createBusinessRaw(Map<String, dynamic> params) async {
    createRawCalled = true;
    lastRawParams = params;
    if (shouldFailCreateRaw) throw Exception('Network error');
    // ⚠️  BusinessModel.fromJson parse many2one field dạng Map (không phải List).
    // Truyền null/false cho các field không cần thiết trong test để tránh crash.
    // Chỉ giữ các field primitive mà fromJson có thể handle an toàn.
    return {
      'result': {
        'data': {
          'id': 999,
          'name': 'BT-2024-001',
          'state': 'validate',
          'date_from': '2024-06-01 08:00:00',
          'date_to': '2024-06-01 17:00:00',
          'description': 'Họp đối tác',
          // many2one: để null — fromJson phải handle được null
          'employee_id': null,
          'holiday_status_id': null,
          'business_trip_type_id': null,
          'location': null,
          'transport': null,
          // one2many / many2many: list rỗng
          'approver_ids': [],
          'attachment_ids': [],
        },
      },
    };
  }
}

// ════════════════════════════════════════════════════════════════
//  HELPERS
// ════════════════════════════════════════════════════════════════

/// Tạo controller đã được init với fakeRepo, đợi async onInit xong.
Future<CreateBusinessController> buildController(
  FakeBusinessRepository fakeRepo, {
  bool isWorkFromHome = false,
}) async {
  Get.routing.args = {'isWorkFromHome': isWorkFromHome};
  final ctrl = Get.put(
    CreateBusinessController(businessRepo: fakeRepo),
  );
  // Đợi tất cả Future trong onInit hoàn thành
  await Future.delayed(Duration.zero);
  return ctrl;
}

/// Điền đủ dữ liệu hợp lệ vào controller (business trip thường).
void fillValidBusinessTrip(CreateBusinessController ctrl) {
  ctrl.startDate.value = DateTime(2024, 6, 1, 8, 0, 0);
  ctrl.endDate.value = DateTime(2024, 6, 1, 17, 0, 0);
  ctrl.locationBusinessController.text = 'Văn phòng đối tác';
  ctrl.reasonController.text = 'Họp đối tác Q2';
  ctrl.selectedLocation.value = ctrl.locations.first;
  ctrl.selectedTransport.value = ctrl.transports.first;
  ctrl.selectedBusinessTripType.value = ctrl.allBusinessTripTypes.first;
  ctrl.selectedApprovers.assignAll([UserId(id: 1, name: 'Nguyễn Văn A')]);
}

// ════════════════════════════════════════════════════════════════
//  TEST SUITE
// ════════════════════════════════════════════════════════════════

void main() {
  late FakeBusinessRepository fakeRepo;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('vi', null);
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;
    fakeRepo = FakeBusinessRepository();
  });

  tearDown(() {
    Get.reset();
  });

  // ──────────────────────────────────────────────────────────────
  group('🚀 Initialization', () {
    test('onInit gọi đúng 3 API và load đủ data', () async {
      final ctrl = await buildController(fakeRepo);

      expect(fakeRepo.getTypesCalled, isTrue, reason: 'phải gọi getBusinessTripTypes');
      expect(fakeRepo.fetchLocationsCalled, isTrue, reason: 'phải gọi fetchLocations');
      expect(fakeRepo.fetchTransportsCalled, isTrue, reason: 'phải gọi fetchTransports');

      // Data được load vào state
      expect(ctrl.locations, hasLength(2));
      expect(ctrl.transports, hasLength(2));
    });

    test('isWorkFromHome = false → chỉ load category không phải WFH', () async {
      final ctrl = await buildController(fakeRepo, isWorkFromHome: false);

      // Category WFH (id=20) bị loại ra
      expect(ctrl.businessTripCategories.every((c) => c.isWfh == false), isTrue);
      // allBusinessTripTypes chỉ chứa type của category thường
      expect(ctrl.allBusinessTripTypes.any((t) => t.id == 21), isFalse);
      expect(ctrl.allBusinessTripTypes.any((t) => t.id == 11), isTrue);
    });

    test('isWorkFromHome = true → chỉ load WFH category', () async {
      final ctrl = await buildController(fakeRepo, isWorkFromHome: true);

      expect(ctrl.businessTripCategories.every((c) => c.isWfh == true), isTrue);
      expect(ctrl.allBusinessTripTypes.any((t) => t.id == 21), isTrue);
      expect(ctrl.allBusinessTripTypes.any((t) => t.id == 11), isFalse);
    });

    test('selectedBusinessTripType được set mặc định là type đầu tiên', () async {
      final ctrl = await buildController(fakeRepo);
      expect(ctrl.selectedBusinessTripType.value, equals(ctrl.allBusinessTripTypes.first));
    });

    test('selectedLocation và selectedTransport được set mặc định', () async {
      final ctrl = await buildController(fakeRepo);
      expect(ctrl.selectedLocation.value, equals(ctrl.locations.first));
      expect(ctrl.selectedTransport.value, equals(ctrl.transports.first));
    });
  });

  // ──────────────────────────────────────────────────────────────
  group('⏱ calculateTime', () {
    late CreateBusinessController ctrl;

    setUp(() => ctrl = CreateBusinessController(businessRepo: fakeRepo));

    test('trả về rỗng khi chưa có ngày', () {
      expect(ctrl.calculateTime(), '');
    });

    test('tính đúng khi chỉ có giờ (< 1 ngày)', () {
      ctrl.startDate.value = DateTime(2024, 1, 1, 8, 0);
      ctrl.endDate.value = DateTime(2024, 1, 1, 12, 30);
      expect(ctrl.calculateTime(), '4 giờ');
    });

    test('tính đúng khi có ngày + giờ', () {
      ctrl.startDate.value = DateTime(2024, 1, 1, 8, 0);
      ctrl.endDate.value = DateTime(2024, 1, 2, 10, 0);
      expect(ctrl.calculateTime(), '1 ngày 2 giờ');
    });

    test('trả về lỗi khi endDate < startDate', () {
      ctrl.startDate.value = DateTime(2024, 1, 2);
      ctrl.endDate.value = DateTime(2024, 1, 1);
      expect(ctrl.calculateTime(), 'Ngày không hợp lệ');
    });

    test('đúng 24 giờ → 1 ngày 0 giờ', () {
      ctrl.startDate.value = DateTime(2024, 1, 1, 8, 0);
      ctrl.endDate.value = DateTime(2024, 1, 2, 8, 0);
      expect(ctrl.calculateTime(), '1 ngày 0 giờ');
    });
  });

  // ──────────────────────────────────────────────────────────────
  group('📂 File Management', () {
    late CreateBusinessController ctrl;

    setUp(() => ctrl = CreateBusinessController(businessRepo: fakeRepo));

    test('addUploadedFiles thêm file mới', () {
      final f1 = PlatformFile(name: 'photo.jpg', size: 1024);
      final f2 = PlatformFile(name: 'report.pdf', size: 2048);
      ctrl.addUploadedFiles([f1, f2]);
      expect(ctrl.uploadedFiles, hasLength(2));
    });

    test('addUploadedFiles không thêm file trùng (cùng name + size)', () {
      final f1 = PlatformFile(name: 'photo.jpg', size: 1024);
      ctrl.addUploadedFiles([f1]);
      ctrl.addUploadedFiles([f1]); // duplicate
      expect(ctrl.uploadedFiles, hasLength(1));
    });

    test('addUploadedFiles thêm được file cùng tên nhưng khác size', () {
      final f1 = PlatformFile(name: 'photo.jpg', size: 1024);
      final f2 = PlatformFile(name: 'photo.jpg', size: 2048); // khác size
      ctrl.addUploadedFiles([f1, f2]);
      expect(ctrl.uploadedFiles, hasLength(2));
    });

    test('totalFileSizeKB tính đúng', () {
      ctrl.addUploadedFiles([
        PlatformFile(name: 'a.jpg', size: 512 * 1024),
        PlatformFile(name: 'b.jpg', size: 512 * 1024),
      ]);
      expect(ctrl.totalFileSizeKB, equals(1024.0));
    });
  });

  // ──────────────────────────────────────────────────────────────
  group('👥 Approver Logic', () {
    test('checkGetApprover gọi getApprover khi đủ điều kiện', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.selectedBusinessTripType.value = ctrl.allBusinessTripTypes.first;
      ctrl.startDate.value = DateTime(2024, 6, 1, 8);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17);

      ctrl.checkGetApprover();
      await Future.delayed(Duration.zero);

      expect(fakeRepo.getApproverCalled, isTrue);
      expect(ctrl.listApprovers, isNotEmpty);
      expect(ctrl.timeDisplays.value, '8 giờ');
    });

    test('checkGetApprover không gọi khi thiếu ngày', () async {
      final ctrl = await buildController(fakeRepo);
      fakeRepo.getApproverCalled = false; // reset sau onInit
      ctrl.checkGetApprover();
      await Future.delayed(Duration.zero);
      expect(fakeRepo.getApproverCalled, isFalse);
    });

    test('loadApprovers khởi tạo selectedApprovers với null', () {
      final ctrl = CreateBusinessController(businessRepo: fakeRepo);
      ctrl.loadApprovers([
        ApproverIds(userIds: [UserId(id: 1, name: 'A')]),
        ApproverIds(userIds: [UserId(id: 2, name: 'B')]),
      ]);
      expect(ctrl.selectedApprovers, hasLength(2));
      expect(ctrl.selectedApprovers.every((e) => e == null), isTrue);
    });

    test('updateSelectedApprover cập nhật đúng index', () {
      final ctrl = CreateBusinessController(businessRepo: fakeRepo);
      ctrl.loadApprovers([
        ApproverIds(userIds: [UserId(id: 1, name: 'A'), UserId(id: 2, name: 'B')]),
      ]);
      final userB = UserId(id: 2, name: 'B');
      ctrl.updateSelectedApprover(0, userB);
      expect(ctrl.selectedApprovers[0]?.id, 2);
    });

    test('updateSelectedApprover không crash khi index out of range', () {
      final ctrl = CreateBusinessController(businessRepo: fakeRepo);
      ctrl.loadApprovers([]);
      expect(() => ctrl.updateSelectedApprover(99, UserId(id: 1, name: 'X')), returnsNormally);
    });
  });

  // ──────────────────────────────────────────────────────────────
  group('🔍 findCategoryIdForSelectedType', () {
    test('trả về đúng categoryId cho type được chọn', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.selectedBusinessTripType.value = BusinessTripType(id: 11, name: 'Type 1.1');
      expect(ctrl.findCategoryIdForSelectedType(), 10);
    });

    test('trả về null khi không có type nào được chọn', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.selectedBusinessTripType.value = null;
      expect(ctrl.findCategoryIdForSelectedType(), isNull);
    });

    test('trả về null khi type không thuộc category nào', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.selectedBusinessTripType.value = BusinessTripType(id: 999, name: 'Unknown');
      expect(ctrl.findCategoryIdForSelectedType(), isNull);
    });
  });

  // ──────────────────────────────────────────────────────────────
  group('✅ createBusiness – Validation', () {
    test('thất bại khi chưa có ngày bắt đầu / kết thúc', () async {
      final ctrl = await buildController(fakeRepo);
      expect(await ctrl.createBusiness(), isFalse);
      expect(fakeRepo.createRawCalled, isFalse);
    });

    test('thất bại khi startDate > endDate', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.startDate.value = DateTime(2024, 6, 2);
      ctrl.endDate.value = DateTime(2024, 6, 1);
      expect(await ctrl.createBusiness(), isFalse);
    });

    test('thất bại khi startDate == endDate', () async {
      final ctrl = await buildController(fakeRepo);
      final date = DateTime(2024, 6, 1, 8);
      ctrl.startDate.value = date;
      ctrl.endDate.value = date;
      expect(await ctrl.createBusiness(), isFalse);
    });

    test('thất bại khi chưa chọn selectedLocation', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.startDate.value = DateTime(2024, 6, 1, 8);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17);
      ctrl.selectedLocation.value = null;
      expect(await ctrl.createBusiness(), isFalse);
    });

    test('thất bại khi locationPoint rỗng (business trip thường)', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.startDate.value = DateTime(2024, 6, 1, 8);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17);
      ctrl.locationBusinessController.text = ''; // rỗng
      ctrl.selectedLocation.value = ctrl.locations.first;
      expect(await ctrl.createBusiness(), isFalse);
    });

    test('WFH bỏ qua validation locationPoint rỗng', () async {
      final ctrl = await buildController(fakeRepo, isWorkFromHome: true);
      ctrl.startDate.value = DateTime(2024, 6, 1, 8);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17);
      ctrl.locationBusinessController.text = ''; // rỗng — nhưng WFH nên OK
      ctrl.selectedLocation.value = ctrl.locations.first;
      ctrl.selectedBusinessTripType.value = ctrl.allBusinessTripTypes.first;
      ctrl.selectedTransport.value = ctrl.transports.first;
      ctrl.selectedApprovers.assignAll([UserId(id: 1, name: 'A')]);
      // WFH không cần transport/location_point trong payload
      final result = await ctrl.createBusiness();
      expect(result, isTrue);
    });

    test('thất bại khi chưa chọn businessTripType', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.startDate.value = DateTime(2024, 6, 1, 8);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17);
      ctrl.locationBusinessController.text = 'Paris';
      ctrl.selectedLocation.value = ctrl.locations.first;
      ctrl.selectedBusinessTripType.value = null;
      expect(await ctrl.createBusiness(), isFalse);
    });

    test('thất bại khi chưa chọn transport', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.startDate.value = DateTime(2024, 6, 1, 8);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17);
      ctrl.locationBusinessController.text = 'Paris';
      ctrl.selectedLocation.value = ctrl.locations.first;
      ctrl.selectedBusinessTripType.value = ctrl.allBusinessTripTypes.first;
      ctrl.selectedTransport.value = null;
      expect(await ctrl.createBusiness(), isFalse);
    });

    test('thất bại khi selectedApprovers rỗng', () async {
      final ctrl = await buildController(fakeRepo);
      ctrl.startDate.value = DateTime(2024, 6, 1, 8);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17);
      ctrl.locationBusinessController.text = 'Paris';
      ctrl.selectedLocation.value = ctrl.locations.first;
      ctrl.selectedBusinessTripType.value = ctrl.allBusinessTripTypes.first;
      ctrl.selectedTransport.value = ctrl.transports.first;
      ctrl.selectedApprovers.clear();
      expect(await ctrl.createBusiness(), isFalse);
    });

    test('thất bại khi timeDisplays là "0 giờ"', () async {
      final ctrl = await buildController(fakeRepo);
      fillValidBusinessTrip(ctrl);
      ctrl.timeDisplays.value = '0 giờ';
      expect(await ctrl.createBusiness(), isFalse);
    });
  });

  // ──────────────────────────────────────────────────────────────
  group('📤 createBusiness – Submit Payload', () {
    // ── Helper: chạy createBusiness và trả về params đã gửi ──────
    // Dùng callback để capture params TRƯỚC khi controller parse response,
    // tránh bị ảnh hưởng bởi BusinessModel.fromJson.
    Future<Map<String, dynamic>?> capturePayload(
      CreateBusinessController ctrl,
    ) async {
      Map<String, dynamic>? captured;
      // Override createBusinessRaw để capture params, sau đó vẫn throw
      // để controller vào catch branch (trả false) — nhưng captured đã có data.
      // Ta làm điều này bằng cách set flag và đọc lastRawParams sau call.
      await ctrl.createBusiness();
      return fakeRepo.lastRawParams;
    }

    test('gửi đúng payload khi tất cả hợp lệ', () async {
      final ctrl = await buildController(fakeRepo);
      fillValidBusinessTrip(ctrl);

      // Gọi createBusiness — kết quả true/false tuỳ fromJson
      // nhưng params đã được lưu vào lastRawParams bởi fake repo
      await ctrl.createBusiness();

      // Quan trọng: verify params đúng trước khi quan tâm return value
      expect(fakeRepo.createRawCalled, isTrue, reason: 'API phải được gọi');

      final params = fakeRepo.lastRawParams!['params'] as Map<String, dynamic>;
      expect(params['date_from'], '2024-06-01 08:00:00');
      expect(params['date_to'], '2024-06-01 17:00:00');
      expect(params['description'], 'Họp đối tác Q2');
      expect(params['location_point'], 'Văn phòng đối tác');
      expect(params['location'], 1);
      expect(params['transport'], 'car');
    });

    test('payload WFH không có location / location_point / transport', () async {
      final ctrl = await buildController(fakeRepo, isWorkFromHome: true);
      ctrl.startDate.value = DateTime(2024, 6, 1, 8, 0, 0);
      ctrl.endDate.value = DateTime(2024, 6, 1, 17, 0, 0);
      ctrl.reasonController.text = 'WFH meeting';
      ctrl.selectedLocation.value = ctrl.locations.first;
      ctrl.selectedBusinessTripType.value = ctrl.allBusinessTripTypes.first;
      ctrl.selectedTransport.value = ctrl.transports.first;
      ctrl.selectedApprovers.assignAll([UserId(id: 1, name: 'A')]);

      await ctrl.createBusiness();

      expect(fakeRepo.createRawCalled, isTrue);
      final params = fakeRepo.lastRawParams!['params'] as Map<String, dynamic>;
      expect(params.containsKey('location'), isFalse);
      expect(params.containsKey('location_point'), isFalse);
      expect(params.containsKey('transport'), isFalse);
    });

    test('approver_ids build đúng format [[0,0,{user_id,state}]]', () async {
      final ctrl = await buildController(fakeRepo);
      fillValidBusinessTrip(ctrl);

      await ctrl.createBusiness();

      expect(fakeRepo.createRawCalled, isTrue);
      final params = fakeRepo.lastRawParams!['params'] as Map<String, dynamic>;
      final approverIds = params['approver_ids'] as List;
      expect(approverIds, hasLength(1));
      final entry = approverIds[0] as List;
      expect(entry[0], 0);
      expect(entry[1], 0);
      expect((entry[2] as Map)['user_id'], 1);
      expect((entry[2] as Map)['state'], 'pending');
    });

    test('trả về false và không crash khi API throw exception', () async {
      fakeRepo.shouldFailCreateRaw = true;
      final ctrl = await buildController(fakeRepo);
      fillValidBusinessTrip(ctrl);

      final result = await ctrl.createBusiness();
      expect(result, isFalse);
    });

    test('holiday_status_id là categoryId của type được chọn', () async {
      final ctrl = await buildController(fakeRepo);
      fillValidBusinessTrip(ctrl);
      // type id=11 thuộc category id=10
      ctrl.selectedBusinessTripType.value = BusinessTripType(id: 11, name: 'Type 1.1');

      await ctrl.createBusiness();

      expect(fakeRepo.createRawCalled, isTrue);
      final params = fakeRepo.lastRawParams!['params'] as Map<String, dynamic>;
      expect(params['holiday_status_id'], 10);
    });

    test('API không được gọi khi validation fail', () async {
      final ctrl = await buildController(fakeRepo);
      // Không set startDate/endDate → validation fail
      final result = await ctrl.createBusiness();

      expect(result, isFalse);
      expect(fakeRepo.createRawCalled, isFalse);
      expect(fakeRepo.lastRawParams, isNull);
    });
  });
}
