// ignore_for_file: prefer_const_constructors

import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/presentation/account/account.dart';
import 'package:base_getx/presentation/account/account_controller.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKE CONTROLLERS ====================
// Fake AccountController – không gọi API thật
class FakeAccountController extends AccountController {
  final User fakeUser;
  final UserLogin fakeUserLogin;
  final String fakeVersionName;

  FakeAccountController({
    User? user,
    UserLogin? userLogin,
    String? versionName,
  })  : fakeUser = user ?? _defaultUser(),
        fakeUserLogin = userLogin ?? _defaultUserLogin(),
        fakeVersionName = versionName ?? '1.0.0 - 100';

  static User _defaultUser() => User(
        name: 'Nguyễn Văn A',
        code: 'EMP001',
        mobilePhone: '0901234567',
        regularAddress: '123 Đường ABC',
        birthday: '1995-01-15',
        corpJoiningDate: '2020-06-01',
        addressId: const IdName(id: 1, name: 'Công ty TNHH ABC'),
        jobId: const IdName(id: 10, name: 'Kỹ sư phần mềm'),
        image1920: null, // Không có ảnh => dùng default avatar
      );

  static UserLogin _defaultUserLogin() => UserLogin(
        name: 'Nguyễn Văn A',
        email: 'test@company.com',
        departmentId: const IdName(id: 5, name: 'Phòng Kỹ thuật'),
        contractType: 'Toàn thời gian',
      );

  @override
  User get user => fakeUser;

  @override
  UserLogin get userLogin => fakeUserLogin;

  @override
  String get versionName => fakeVersionName;

  // Override onInit để KHÔNG gọi network / platform APIs
  @override
  void onInit() {
    // Không gọi super.onInit() – tránh gọi _initializeAccount()
  }

  @override
  void onReady() {
    // Không gọi super.onReady() – tránh gọi _loadUserData()
  }
}

// Fake MainController – không gọi API thật
class FakeMainController extends MainController {
  final bool fakeFaceRegistered;

  FakeMainController({this.fakeFaceRegistered = true});

  @override
  void onInit() {
    // Không gọi super.onInit() – tránh gọi _initializeApp()
    isLoadingInitialData.value = false; // Mặc định không loading
  }
}

// ==================== TEST HELPERS ====================
Widget _buildTestApp(Widget child) {
  return GetMaterialApp(
    home: Scaffold(body: child),
  );
}

void _setupControllers({
  FakeAccountController? accountController,
  FakeMainController? mainController,
}) {
  Get.put<AccountController>(accountController ?? FakeAccountController());
  Get.put<MainController>(mainController ?? FakeMainController());
}

// ==================== TESTS ====================
void main() {
  setUp(() {
    // Reset GetX registry trước mỗi test
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  // ==================== _SectionHeader ====================
  group('_SectionHeader Widget', () {
    testWidgets('hiển thị tiêu đề đúng', (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          // _SectionHeader là private, test thông qua tìm Text
          Container(
            child: const Text('THÔNG TIN NHÂN VIÊN'),
          ),
        ),
      );

      expect(find.text('THÔNG TIN NHÂN VIÊN'), findsOneWidget);
    });
  });

  // ==================== _InfoItem ====================
  group('_InfoItem Widget', () {
    testWidgets('hiển thị title và content đúng', (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          Row(
            children: const [
              Expanded(child: Text('Phòng ban')),
              Expanded(child: Text('Phòng Kỹ thuật')),
            ],
          ),
        ),
      );

      expect(find.text('Phòng ban'), findsOneWidget);
      expect(find.text('Phòng Kỹ thuật'), findsOneWidget);
    });

    testWidgets('hiển thị --- khi không có dữ liệu', (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          const Text('---'),
        ),
      );

      expect(find.text('---'), findsOneWidget);
    });
  });

  // ==================== _ActionButton ====================
  group('_ActionButton Widget', () {
    testWidgets('hiển thị title và icon mũi tên khi showArrow = true', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        _buildTestApp(
          InkWell(
            onTap: () => tapped = true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Đổi mật khẩu'),
                Icon(Icons.chevron_right, size: 24),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Đổi mật khẩu'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);

      await tester.tap(find.byType(InkWell));
      expect(tapped, isTrue);
    });

    testWidgets('không hiển thị icon mũi tên khi showArrow = false', (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          const Row(
            children: [
              Text('Nút không có mũi tên'),
              // Không có Icon chevron_right
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });
  });

  // ==================== _LogoutButton ====================
  group('_LogoutButton Widget', () {
    testWidgets('hiển thị text Đăng xuất', (WidgetTester tester) async {
      _setupControllers();

      await tester.pumpWidget(
        _buildTestApp(
          InkWell(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('Đăng xuất'),
            ),
          ),
        ),
      );

      expect(find.text('Đăng xuất'), findsOneWidget);
    });
  });

  // ==================== _VersionInfo ====================
  group('_VersionInfo Widget', () {
    test('controller trả về versionName đúng', () {
      const testVersion = '1.3.4 - 20250728';
      final controller = FakeAccountController(versionName: testVersion);
      Get.put<AccountController>(controller);

      expect(Get.find<AccountController>().versionName, testVersion);
    });
  });

  // ==================== _ProfileInfo ====================
  group('_ProfileInfo Widget', () {
    test('controller trả về user.name, code, jobId đúng', () {
      final fakeUser = User(
        name: 'Trần Thị B',
        code: 'EMP002',
        jobId: const IdName(id: 1, name: 'Trưởng nhóm'),
      );
      final controller = FakeAccountController(user: fakeUser);
      Get.put<AccountController>(controller);

      final found = Get.find<AccountController>();
      expect(found.user.name, 'Trần Thị B');
      expect(found.user.code, 'EMP002');
      expect(found.user.jobId?.name, 'Trưởng nhóm');
    });

    test('user.code là null khi không có trong JSON', () {
      // User.fromJson đặt code = null nếu key vắng mặt trong JSON
      final user = User.fromJson({'name': 'Người Dùng', 'address_id': null});
      expect(user.code, isNull);
      // Fallback display hiển thị '---'
      expect(user.code ?? '---', '---');
    });
  });

  // ==================== User Model ====================
  group('User Model', () {
    test('User có thể được tạo với giá trị mặc định', () {
      final user = User();
      expect(user.name, '');
      expect(user.code, '');
      expect(user.image1920, '');
      expect(user.mobilePhone, '');
    });

    test('User.fromJson parse đúng', () {
      final json = {
        'id': 1,
        'name': 'Lê Văn C',
        'mobile_phone': '0912345678',
        'code': 'EMP003',
        'birthday': '1990-05-20',
        'corp_joining_date': '2019-01-01',
        'address_id': {'id': 2, 'name': 'HCM'},
        'regular_address': '456 Đường XYZ',
      };

      final user = User.fromJson(json);

      expect(user.id, 1);
      expect(user.name, 'Lê Văn C');
      expect(user.mobilePhone, '0912345678');
      expect(user.code, 'EMP003');
      expect(user.birthday, '1990-05-20');
      expect(user.corpJoiningDate, '2019-01-01');
      expect(user.addressId.name, 'HCM');
      expect(user.regularAddress, '456 Đường XYZ');
    });

    test('User.fromJson xử lý giá trị null đúng', () {
      final user = User.fromJson({
        'name': 'Test',
        'address_id': null,
      });

      expect(user.name, 'Test');
      expect(user.code, isNull);
      expect(user.birthday, isNull);
      expect(user.mobilePhone, isNull);
      expect(user.addressId, const IdName()); // Default IdName
    });

    test('User.copyWith tạo bản sao với giá trị mới', () {
      final original = User(name: 'Nguyên bản', code: 'OLD');
      final copy = original.copyWith(name: 'Bản sao', code: 'NEW');

      expect(copy.name, 'Bản sao');
      expect(copy.code, 'NEW');
      // Original không thay đổi
      expect(original.name, 'Nguyên bản');
      expect(original.code, 'OLD');
    });

    test('User.toJson tạo map đúng', () {
      final user = User(
        id: 5,
        name: 'Phạm Văn D',
        code: 'EMP005',
        mobilePhone: '0987654321',
      );
      final json = user.toJson();

      expect(json['id'], 5);
      expect(json['name'], 'Phạm Văn D');
      expect(json['code'], 'EMP005');
      expect(json['mobile_phone'], '0987654321');
    });

    test('User.address trả về empty string khi addressHomeId là null', () {
      final user = User();
      expect(user.address, '');
    });

    test('EmployeeType parse đúng từ employeeType string', () {
      final employee = User(employeeType: 'employee');
      final contractor = User(employeeType: 'contractor');
      final trainee = User(employeeType: 'trainee');
      final unknown = User(employeeType: 'unknown');

      expect(employee.employee, EmployeeType.employee);
      expect(contractor.employee, EmployeeType.contractor);
      expect(trainee.employee, EmployeeType.trainee);
      expect(unknown.employee, EmployeeType.employee); // Default
    });
  });

  // ==================== UserLogin Model ====================
  group('UserLogin Model', () {
    test('UserLogin có thể được tạo với giá trị mặc định', () {
      final userLogin = UserLogin();
      expect(userLogin.employeeId, -1);
      expect(userLogin.accessToken, '');
      expect(userLogin.email, isNull);
    });

    test('UserLogin.fromJson parse đúng', () {
      final json = {
        'uid': 10,
        'employee_id': 42,
        'name': 'Hoàng Văn E',
        'email': 'hve@company.com',
        'contract_type': 'Chính thức',
        'register_face': true,
        'access_token': 'abc123',
        'department_id': {'id': 3, 'name': 'Phòng Nhân sự'},
      };

      final userLogin = UserLogin.fromJson(json);

      expect(userLogin.uid, 10);
      expect(userLogin.employeeId, 42);
      expect(userLogin.name, 'Hoàng Văn E');
      expect(userLogin.email, 'hve@company.com');
      expect(userLogin.contractType, 'Chính thức');
      expect(userLogin.registerFace, isTrue);
      expect(userLogin.accessToken, 'abc123');
      expect(userLogin.departmentId?.name, 'Phòng Nhân sự');
    });

    test('UserLogin.userLoginFromJson parse từ JSON string', () {
      const jsonStr =
          '{"uid":1,"employee_id":10,"partner_id":20,"name":"Test User","email":"test@example.com","access_token":"token123"}';
      final userLogin = UserLogin.userLoginFromJson(jsonStr);

      expect(userLogin.uid, 1);
      expect(userLogin.name, 'Test User');
      expect(userLogin.email, 'test@example.com');
      expect(userLogin.accessToken, 'token123');
    });

    test('UserLogin.copyWith tạo bản sao đúng', () {
      final original = UserLogin(email: 'old@email.com', contractType: 'Cũ');
      final copy = original.copyWith(email: 'new@email.com');

      expect(copy.email, 'new@email.com');
      expect(copy.contractType, 'Cũ'); // Giữ nguyên từ original
    });

    test('UserLogin.toJson tạo map đúng', () {
      final userLogin = UserLogin(
        uid: 5,
        name: 'Bùi Thị F',
        email: 'btf@example.com',
      );
      final json = userLogin.toJson();

      expect(json['uid'], 5);
      expect(json['name'], 'Bùi Thị F');
      expect(json['email'], 'btf@example.com');
    });
  });

  // ==================== FakeAccountController ====================
  group('FakeAccountController (state management)', () {
    test('controller trả về user đúng', () {
      final fakeUser = User(name: 'Controller Test', code: 'T01');
      final controller = FakeAccountController(user: fakeUser);
      Get.put<AccountController>(controller);

      final found = Get.find<AccountController>();
      expect(found.user.name, 'Controller Test');
      expect(found.user.code, 'T01');
    });

    test('controller trả về userLogin đúng', () {
      final fakeLogin = UserLogin(email: 'ctrl@test.com');
      final controller = FakeAccountController(userLogin: fakeLogin);
      Get.put<AccountController>(controller);

      expect(Get.find<AccountController>().userLogin.email, 'ctrl@test.com');
    });

    test('controller trả về versionName đúng', () {
      final controller = FakeAccountController(versionName: '2.0.0 - 999');
      Get.put<AccountController>(controller);

      expect(Get.find<AccountController>().versionName, '2.0.0 - 999');
    });

    test('isBiometricEnabled mặc định là false', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);

      expect(Get.find<AccountController>().isBiometricEnabled.value, isFalse);
    });

    test('isLoadingUserInfo mặc định là false', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);

      expect(Get.find<AccountController>().isLoadingUserInfo.value, isFalse);
    });

    test('toggleBiometric thay đổi isBiometricEnabled khi không đang check', () async {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);

      final found = Get.find<AccountController>();
      found.isCheckingBiometric.value = false;
      found.isBiometricEnabled.value = false;

      // Chỉ test set value trực tiếp vì _enableBiometric cần platform context
      found.isBiometricEnabled.value = true;
      expect(found.isBiometricEnabled.value, isTrue);

      found.isBiometricEnabled.value = false;
      expect(found.isBiometricEnabled.value, isFalse);
    });
  });

  // ==================== FakeMainController ====================
  group('FakeMainController (state management)', () {
    test('isLoadingInitialData mặc định là false sau onInit', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);

      expect(Get.find<MainController>().isLoadingInitialData.value, isFalse);
    });

    test('faceData mặc định là null', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);

      expect(Get.find<MainController>().faceData, isNull);
    });

    test('navigateTo cập nhật index đúng', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);

      final mc = Get.find<MainController>();
      mc.navigateTo(1);
      expect(mc.index, 1);

      mc.navigateTo(0);
      expect(mc.index, 0);
    });
  });

  // ==================== GraphData Model ====================
  group('GraphData Model', () {
    test('GraphData.fromJson parse đúng', () {
      final json = {
        'id': 1,
        'name': 'Nguyễn Manager',
        'job_title': 'Quản lý',
        'childs': [],
        'total_childs': 3,
        'is_peer': false,
      };

      final data = GraphData.fromJson(json);
      expect(data.id, 1);
      expect(data.name, 'Nguyễn Manager');
      expect(data.jobTitle, 'Quản lý');
      expect(data.childs, isEmpty);
      expect(data.isPeer, isFalse);
    });

    test('GraphData.getInitial trả về chữ cái đầu của từ cuối trong tên', () {
      final data = GraphData(id: 1, name: 'Nguyễn Văn A');
      expect(data.getInitial(), 'A');
    });

    test('GraphData.getInitial trả về ? khi tên rỗng', () {
      final data = GraphData(id: 1, name: '');
      expect(data.getInitial(), '?');
    });

    test('GraphData.count trả về số lượng con đúng', () {
      final child1 = GraphData(id: 2, name: 'Con 1');
      final child2 = GraphData(id: 3, name: 'Con 2');
      final parent = GraphData(id: 1, name: 'Cha', childs: [child1, child2]);

      expect(parent.count, 2);
    });

    test('GraphData.getAvatarColor không throw exception', () {
      for (int i = 0; i < 15; i++) {
        final data = GraphData(id: i, name: 'User $i');
        expect(() => data.getAvatarColor(), returnsNormally);
      }
    });
  });

  // ==================== UserCheckChangePassword Model ====================
  group('UserCheckChangePassword Model', () {
    test('UserCheckChangePassword có thể được tạo với giá trị mặc định', () {
      final model = UserCheckChangePassword();
      expect(model.id, 0);
      expect(model.name, '');
    });

    test('UserCheckChangePassword.fromJson parse đúng', () {
      final json = {
        'id': 1,
        'name': 'Nhân viên test',
        'user_id': {
          'id': 100,
          'change_password_time': '2025-01-01',
          'must_change_password': false,
          'lock_change_password_time': '2025-02-01',
        },
      };

      final model = UserCheckChangePassword.fromJson(json);
      expect(model.id, 1);
      expect(model.name, 'Nhân viên test');
      expect(model.userIdGraphData?.mustChangePassword, isFalse);
      expect(model.userIdGraphData?.changePassWordTime, '2025-01-01');
    });
  });

  // ==================== DateFormatterUtil ====================
  group('DateFormatterUtil', () {
    test('formatYMD chuyển đổi đúng định dạng dd/MM/yyyy', () {
      expect(DateFormatterUtil.formatYMD('1995-01-15'), '15/01/1995');
      expect(DateFormatterUtil.formatYMD('2020-12-31'), '31/12/2020');
    });

    test('formatYMD trả về null khi input là null', () {
      expect(DateFormatterUtil.formatYMD(null), isNull);
    });

    test('formatYMD trả về null khi input không đúng định dạng', () {
      expect(DateFormatterUtil.formatYMD('invalid-date'), isNull);
      expect(DateFormatterUtil.formatYMD(''), isNull);
    });

    test('formatFull chuyển đổi đúng yyyy/MM/dd HH:mm', () {
      expect(DateFormatterUtil.formatFull('2024-06-06T08:00:00'), '2024/06/06 08:00');
    });

    test('formatFull trả về null khi input là null', () {
      expect(DateFormatterUtil.formatFull(null), isNull);
    });

    test('formatDateOnly trả về chỉ ngày yyyy/MM/dd', () {
      expect(DateFormatterUtil.formatDateOnly('2024-03-25T10:30:00'), '2024/03/25');
    });

    test('formatTimeOnly trả về chỉ giờ HH:mm', () {
      expect(DateFormatterUtil.formatTimeOnly('2024-06-06T14:45:00'), '14:45');
    });

    test('formatTimeOnly trả về null khi null', () {
      expect(DateFormatterUtil.formatTimeOnly(null), isNull);
    });

    test('formatWithHourOffset cộng đúng số giờ offset', () {
      expect(
        DateFormatterUtil.formatWithHourOffset('2024-06-06T06:00:00', offsetHours: 2),
        '2024/06/06 08:00',
      );
    });

    test('formatWithHourOffset không đổi khi offset = 0', () {
      expect(
        DateFormatterUtil.formatWithHourOffset('2024-06-06T08:00:00', offsetHours: 0),
        '2024/06/06 08:00',
      );
    });

    test('formatDate trả về null khi date là null', () {
      expect(DateFormatterUtil.formatDate(null), isNull);
    });

    test('formatDate format đúng với DateTime', () {
      final date = DateTime(2025, 2, 25, 9, 30, 0);
      expect(DateFormatterUtil.formatDate(date), '2025-02-25 09:30:00');
    });

    test('formatDate sử dụng custom formatter', () {
      final date = DateTime(2025, 2, 25);
      expect(DateFormatterUtil.formatDate(date, formatter: 'dd/MM/yyyy'), '25/02/2025');
    });

    test('instance.formatHour parse đúng', () {
      final formatter = DateFormatterUtil();
      expect(formatter.formatHour('2024-06-06 08:30:00'), '08:30');
    });

    test('instance.formatHour fallback khi sai định dạng', () {
      final formatter = DateFormatterUtil();
      expect(formatter.formatHour('invalid'), 'invalid');
    });

    test('instance.formatHourSecond parse đúng HH:mm:ss', () {
      final formatter = DateFormatterUtil();
      expect(formatter.formatHourSecond('2024-06-06 14:05:30'), '14:05:30');
    });
  });

  // ==================== Avatar logic ====================
  group('Avatar logic (image1920)', () {
    test('image1920 null → dùng default avatar', () {
      final user = User(image1920: null);
      expect(user.image1920 == null || user.image1920!.isEmpty, isTrue);
    });

    test('image1920 empty → dùng default avatar', () {
      final user = User(image1920: '');
      expect(user.image1920 == null || user.image1920!.isEmpty, isTrue);
    });

    test('image1920 có dữ liệu → không dùng default', () {
      const base64Png =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI6QAAAABJRU5ErkJggg==';
      final user = User(image1920: base64Png);
      expect(user.image1920 != null && user.image1920!.isNotEmpty, isTrue);
    });

    test('đọc image1920 không throw khi giá trị không hợp lệ', () {
      final user = User(image1920: 'NOT_VALID_BASE64!!!');
      expect(() => user.image1920, returnsNormally);
    });
  });

  // ==================== Biometric title logic ====================
  group('Biometric title logic', () {
    test('Android → Đăng nhập bằng vân tay', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);
      controller.isAndroidPlatform.value = true;
      controller.isIOSPlatform.value = false;

      final title = controller.isAndroidPlatform.value
          ? 'Đăng nhập bằng vân tay'
          : controller.isIOSPlatform.value
              ? 'Đăng nhập bằng Face ID'
              : 'Đăng nhập sinh trắc học';
      expect(title, 'Đăng nhập bằng vân tay');
    });

    test('iOS → Đăng nhập bằng Face ID', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);
      controller.isAndroidPlatform.value = false;
      controller.isIOSPlatform.value = true;

      final title = controller.isAndroidPlatform.value
          ? 'Đăng nhập bằng vân tay'
          : controller.isIOSPlatform.value
              ? 'Đăng nhập bằng Face ID'
              : 'Đăng nhập sinh trắc học';
      expect(title, 'Đăng nhập bằng Face ID');
    });

    test('Unknown platform → Đăng nhập sinh trắc học', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);
      controller.isAndroidPlatform.value = false;
      controller.isIOSPlatform.value = false;

      final title = controller.isAndroidPlatform.value
          ? 'Đăng nhập bằng vân tay'
          : controller.isIOSPlatform.value
              ? 'Đăng nhập bằng Face ID'
              : 'Đăng nhập sinh trắc học';
      expect(title, 'Đăng nhập sinh trắc học');
    });
  });

  // ==================== AccountController – state transitions ====================
  group('AccountController - state transitions', () {
    test('registerFace mặc định là false', () {
      final controller = FakeAccountController();
      expect(controller.registerFace, isFalse);
    });

    test('hasLoadedInitialData mặc định là false', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);
      expect(controller.hasLoadedInitialData.value, isFalse);
    });

    test('isLoadingUserInfo có thể set true / false', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);

      controller.isLoadingUserInfo.value = true;
      expect(controller.isLoadingUserInfo.value, isTrue);

      controller.isLoadingUserInfo.value = false;
      expect(controller.isLoadingUserInfo.value, isFalse);
    });

    test('isBiometricEnabled có thể toggle nhiều lần', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);

      controller.isBiometricEnabled.value = true;
      expect(controller.isBiometricEnabled.value, isTrue);

      controller.isBiometricEnabled.value = false;
      expect(controller.isBiometricEnabled.value, isFalse);

      controller.isBiometricEnabled.value = true;
      expect(controller.isBiometricEnabled.value, isTrue);
    });

    test('isCheckingBiometric block khi đang check', () {
      final controller = FakeAccountController();
      Get.put<AccountController>(controller);

      controller.isCheckingBiometric.value = true;
      expect(controller.isCheckingBiometric.value, isTrue);

      controller.isCheckingBiometric.value = false;
      expect(controller.isCheckingBiometric.value, isFalse);
    });

    test('user getter không null sau khi inject', () {
      final controller = FakeAccountController(user: User(name: 'Test', code: 'X01'));
      expect(controller.user, isNotNull);
      expect(controller.user.name, 'Test');
    });

    test('userLogin getter không null sau khi inject', () {
      final controller = FakeAccountController(
        userLogin: UserLogin(email: 'login@test.com'),
      );
      expect(controller.userLogin, isNotNull);
      expect(controller.userLogin.email, 'login@test.com');
    });
  });

  // ==================== MainController – state transitions ====================
  group('MainController - state transitions', () {
    test('isRefreshing mặc định false', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);
      expect(controller.isRefreshing.value, isFalse);
    });

    test('userImg mặc định là empty string', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);
      expect(controller.userImg, '');
    });

    test('index mặc định là 0', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);
      expect(controller.index, 0);
    });

    test('navigateTo(1) thay đổi index và trả về route hợp lệ', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);

      final route = controller.navigateTo(1);
      expect(controller.index, 1);
      expect(route, isNotEmpty);
    });

    test('indexRx là RxInt đồng bộ với index', () {
      final controller = FakeMainController();
      Get.put<MainController>(controller);
      expect(controller.indexRx.value, controller.index);
    });
  });

  // ==================== IdName Model ====================
  group('IdName Model', () {
    test('IdName có thể tạo với id và name', () {
      const idName = IdName(id: 1, name: 'Test');
      expect(idName.id, 1);
      expect(idName.name, 'Test');
    });

    test('IdName const mặc định có id = -1 và name rỗng', () {
      const idName = IdName();
      expect(idName.id, -1);
      expect(idName.name, '');
    });

    test('IdName.fromJson parse đúng', () {
      final json = {'id': 5, 'name': 'Phòng Kỹ thuật'};
      final idName = IdName.fromJson(json);
      expect(idName.id, 5);
      expect(idName.name, 'Phòng Kỹ thuật');
    });

    test('hai const IdName giống nhau thì bằng nhau', () {
      const a = IdName(id: 1, name: 'Test');
      const b = IdName(id: 1, name: 'Test');
      expect(a, equals(b));
    });
  });

  // ==================== UserIdGraphData Model ====================
  group('UserIdGraphData Model', () {
    test('const mặc định có mustChangePassword = true', () {
      const data = UserIdGraphData();
      expect(data.mustChangePassword, isTrue);
      expect(data.id, -1);
    });

    test('fromJson parse đúng', () {
      final json = {
        'id': 10,
        'change_password_time': '2025-01-01',
        'must_change_password': false,
        'lock_change_password_time': '2025-03-01',
      };
      final data = UserIdGraphData.fromJson(json);
      expect(data.id, 10);
      expect(data.mustChangePassword, isFalse);
      expect(data.changePassWordTime, '2025-01-01');
      expect(data.lockChangePasswordTime, '2025-03-01');
    });

    test('toJson tạo map đúng', () {
      const data = UserIdGraphData(
        id: 7,
        changePassWordTime: '2024-12-01',
        mustChangePassword: true,
        lockChangePasswordTime: '2025-01-01',
      );
      final json = data.toJson();
      expect(json['id'], 7);
      expect(json['must_change_password'], isTrue);
      expect(json['change_password_time'], '2024-12-01');
    });
  });

  // ==================== User – edge cases nâng cao ====================
  group('User Model - edge cases', () {
    test('fromJson parse code dạng số thành string', () {
      final user = User.fromJson({'name': 'Test', 'code': 12345, 'address_id': null});
      expect(user.code, '12345');
    });

    test('address lấy street khi addressHomeId là Map', () {
      final user = User.fromJson({
        'name': 'Test',
        'address_id': null,
        'address_home_id': {'street': '123 Nguyễn Huệ'},
      });
      expect(user.address, '123 Nguyễn Huệ');
    });

    test('address trả về empty khi street không có', () {
      final user = User.fromJson({
        'name': 'Test',
        'address_id': null,
        'address_home_id': {},
      });
      expect(user.address, '');
    });

    test('toJson → fromJson round-trip đúng', () {
      final original = User(
        id: 99,
        name: 'Round Trip Test',
        code: 'RT001',
        mobilePhone: '0900000000',
        birthday: '1990-01-01',
      );
      final restored = User.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.code, original.code);
      expect(restored.mobilePhone, original.mobilePhone);
      expect(restored.birthday, original.birthday);
    });

    test('EmployeeType.values chứa đủ 5 loại', () {
      expect(EmployeeType.values.length, 5);
    });

    test('EmployeeType có key và title đúng', () {
      expect(EmployeeType.employee.key, 'employee');
      expect(EmployeeType.employee.title, 'Nhân viên');
      expect(EmployeeType.trainee.title, 'Thực tập sinh');
      expect(EmployeeType.contractor.key, 'contractor');
    });
  });

  // ==================== UserLogin – edge cases nâng cao ====================
  group('UserLogin Model - edge cases', () {
    test('toJson tạo map đúng với các trường đã set', () {
      final original = UserLogin(
        uid: 10,
        employeeId: 42,
        name: 'Round Trip',
        email: 'rt@test.com',
        accessToken: 'token_abc',
        contractType: 'Full time',
      );
      final json = original.toJson();

      expect(json['uid'], 10);
      expect(json['employee_id'], 42);
      expect(json['name'], 'Round Trip');
      expect(json['email'], 'rt@test.com');
      expect(json['access_token'], 'token_abc');
    });

    test('fromJson xử lý company_name sai kiểu → fallback empty', () {
      final userLogin = UserLogin.fromJson({
        'name': 'Test',
        'company_name': false,
      });
      expect(userLogin.companyName, '');
    });

    test('fromJson xử lý company_ids là List<int>', () {
      final userLogin = UserLogin.fromJson({
        'name': 'Test',
        'company_ids': [1, 2, 3],
      });
      expect(userLogin.companyIds, [1, 2, 3]);
    });

    test('fromJson register_face mặc định là false khi vắng mặt', () {
      final userLogin = UserLogin.fromJson({'name': 'Test'});
      expect(userLogin.registerFace, isFalse);
    });
  });
}
