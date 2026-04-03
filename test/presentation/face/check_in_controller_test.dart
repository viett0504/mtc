import 'dart:io';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/location/attendance_location.dart';
import 'package:base_getx/core/models/response_data/base_response.dart';
import 'package:base_getx/core/models/user/face_recognition_result.dart';
import 'package:base_getx/core/repository/face_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/presentation/face/check_in_controller.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

// ─── Fake FaceRepository ──────────────────────────────────────────────────────

class FakeFaceRepository extends Fake implements FaceRepository {
  BaseResponse<FaceRecognitionResult>? checkInResult;
  BaseResponse<dynamic>? registerFaceResult;
  List<AttendanceLocation> locationsResult = [];

  Exception? checkInException;
  Exception? registerFaceException;

  bool checkInCalled = false;
  bool registerFaceCalled = false;
  bool locationsCalled = false;

  File? lastCheckInFile;
  double? lastLat;
  double? lastLong;
  File? lastRegisterFile;

  @override
  Future<BaseResponse<FaceRecognitionResult>?> checkIn(
    File imageFile,
    double lat,
    double long,
  ) async {
    checkInCalled = true;
    lastCheckInFile = imageFile;
    lastLat = lat;
    lastLong = long;
    if (checkInException != null) throw checkInException!;
    return checkInResult;
  }

  @override
  Future<BaseResponse<dynamic>> registerFace(File imageFile) async {
    registerFaceCalled = true;
    lastRegisterFile = imageFile;
    if (registerFaceException != null) throw registerFaceException!;
    return registerFaceResult ?? BaseResponse(code: 200, message: 'OK');
  }

  @override
  Future<List<AttendanceLocation>> getAttendanceLocations() async {
    locationsCalled = true;
    return locationsResult;
  }
}

// ─── Fake UserRepository ──────────────────────────────────────────────────────

class FakeUserRepository extends Fake implements UserRepository {
  @override
  String get userImg => '';
  @override
  int get userId => 1;
  @override
  String get accessToken => 'fake-token';
  @override
  bool get isLogin => true;
}

// ─── Fake PreferenceSource ────────────────────────────────────────────────────

class FakePreferenceSource extends Fake implements PreferenceSource {
  @override
  bool get isLogin => true;
  @override
  String get accessToken => 'fake-token';
  @override
  int get userId => 1;
  @override
  String get fcmToken => '';
  @override
  String get userImage => '';
}

// ─── Fake MainController ─────────────────────────────────────────────────────

class FakeMainController extends MainController {
  bool refreshFaceCalled = false;

  @override
  void onInit() {
    // Override to skip network calls in tests
  }

  @override
  Future<void> refreshFaceData() async {
    refreshFaceCalled = true;
  }
}

// ─── Mock BuildContext ────────────────────────────────────────────────────────

class MockBuildContext extends Fake implements BuildContext {}

// ─── Helpers ─────────────────────────────────────────────────────────────────

AttendanceLocation _makeLocation({int id = 1, String name = 'Văn phòng HN'}) =>
    AttendanceLocation(
      id: id,
      name: name,
      lat: 21.0278,
      long: 105.8342,
      epsilon: 100.0,
    );

BaseResponse<FaceRecognitionResult> _makeCheckInResponse({
  required int code,
  String? flag,
  String? message,
}) =>
    BaseResponse<FaceRecognitionResult>(
      code: code,
      message: message,
      data: flag != null ? FaceRecognitionResult(flag: flag) : null,
    );

/// Make a real geolocator Position for tests
Position _makePosition({double lat = 21.0, double long = 105.0}) => Position(
      latitude: lat,
      longitude: long,
      timestamp: DateTime(2024, 1, 1),
      accuracy: 5.0,
      altitude: 0.0,
      altitudeAccuracy: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );

/// Create a temp file for face image tests
File _makeTempFile() {
  final file = File(p.join(Directory.systemTemp.path, 'test_face.jpg'));
  if (!file.existsSync()) file.writeAsBytesSync([0xFF, 0xD8]); // minimal JPEG magic bytes
  return file;
}

void _registerDeps(FakeFaceRepository fakeRepo) {
  for (final type in [FaceRepository, UserRepository, PreferenceSource]) {
    // Unregister if already registered
    if (type == FaceRepository && Injection.locator.isRegistered<FaceRepository>()) {
      Injection.locator.unregister<FaceRepository>();
    }
    if (type == UserRepository && Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    if (type == PreferenceSource && Injection.locator.isRegistered<PreferenceSource>()) {
      Injection.locator.unregister<PreferenceSource>();
    }
  }
  Injection.locator.registerSingleton<FaceRepository>(fakeRepo);
  Injection.locator.registerSingleton<UserRepository>(FakeUserRepository());
  Injection.locator.registerSingleton<PreferenceSource>(FakePreferenceSource());
}

void _unregisterDeps() {
  if (Injection.locator.isRegistered<FaceRepository>()) {
    Injection.locator.unregister<FaceRepository>();
  }
  if (Injection.locator.isRegistered<UserRepository>()) {
    Injection.locator.unregister<UserRepository>();
  }
  if (Injection.locator.isRegistered<PreferenceSource>()) {
    Injection.locator.unregister<PreferenceSource>();
  }
}

// ─── Main ─────────────────────────────────────────────────────────────────────

void main() {
  late CheckInController controller;
  late FakeFaceRepository fakeRepo;
  late FakeMainController fakeMainController;
  late MockBuildContext mockContext;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeRepo = FakeFaceRepository();
    mockContext = MockBuildContext();
    fakeMainController = FakeMainController();

    // 1) Register MainController via Get so CheckInController.mainController works
    Get.put<MainController>(fakeMainController);

    // 2) Register all GetIt dependencies BEFORE creating CheckInController
    _registerDeps(fakeRepo);

    // 3) Now create the controller — it captures fakeRepo at field init
    controller = Get.put(CheckInController());
  });

  tearDown(() {
    Get.reset();
    _unregisterDeps();
  });

  // ── Initialization ──────────────────────────────────────────────────────────
  group('CheckInController - Initialization', () {
    test('guideText is empty initially', () {
      expect(controller.guideText.value, '');
    });

    test('addressMap is empty initially', () {
      expect(controller.addressMap.value, '');
    });

    test('isNavigating is false initially', () {
      expect(controller.isNavigating.value, isFalse);
    });

    test('locations is empty initially', () {
      expect(controller.locations, isEmpty);
    });

    test('currentPosition is null initially', () {
      expect(controller.currentPosition.value, isNull);
    });

    test('listCompanyPosition is empty initially', () {
      expect(controller.listCompanyPosition, isEmpty);
    });
  });

  // ── loadAttendanceLocations ─────────────────────────────────────────────────
  group('CheckInController - loadAttendanceLocations', () {
    test('success: populates locations and listCompanyPosition', () async {
      fakeRepo.locationsResult = [
        _makeLocation(id: 1, name: 'VP Hà Nội'),
        _makeLocation(id: 2, name: 'VP HCM'),
      ];

      await controller.loadAttendanceLocations();

      expect(controller.locations.length, 2);
      expect(controller.listCompanyPosition.length, 2);
      expect(controller.locations.first.name, 'VP Hà Nội');
      expect(controller.listCompanyPosition.last.name, 'VP HCM');
    });

    test('success: replaces previous locations on reload', () async {
      fakeRepo.locationsResult = [_makeLocation(id: 1)];
      await controller.loadAttendanceLocations();
      expect(controller.locations.length, 1);

      fakeRepo.locationsResult = [_makeLocation(id: 10), _makeLocation(id: 11)];
      await controller.loadAttendanceLocations();

      expect(controller.locations.length, 2);
      expect(controller.listCompanyPosition.length, 2);
    });

    test('success: empty result clears locations', () async {
      fakeRepo.locationsResult = [_makeLocation()];
      await controller.loadAttendanceLocations();

      fakeRepo.locationsResult = [];
      await controller.loadAttendanceLocations();

      expect(controller.locations, isEmpty);
      expect(controller.listCompanyPosition, isEmpty);
    });

    test('success: single location stored correctly', () async {
      fakeRepo.locationsResult = [
        AttendanceLocation(id: 42, name: 'Trụ sở chính', lat: 21.0, long: 105.0, epsilon: 50.0),
      ];

      await controller.loadAttendanceLocations();

      expect(controller.locations.first.id, 42);
      expect(controller.locations.first.epsilon, 50.0);
    });

    test('repo is called once per invocation', () async {
      await controller.loadAttendanceLocations();
      expect(fakeRepo.locationsCalled, isTrue);
    });
  });

  // ── checkInFaceId ───────────────────────────────────────────────────────────
  group('CheckInController - checkInFaceId (repo call verification)', () {
    test('calls repo with correct lat and long (200 success)', () async {
      final file = _makeTempFile();
      final pos = _makePosition(lat: 21.05, long: 105.83);
      fakeRepo.checkInResult = _makeCheckInResponse(
        code: 200,
        flag: StatusFace.success.key,
        message: 'Chấm công thành công',
      );

      try {
        await controller.checkInFaceId(file, pos, mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
      expect(fakeRepo.lastLat, 21.05);
      expect(fakeRepo.lastLong, 105.83);
    });

    test('calls repo with the correct image file', () async {
      final file = _makeTempFile();
      fakeRepo.checkInResult = _makeCheckInResponse(code: 200, flag: StatusFace.success.key);

      try {
        await controller.checkInFaceId(file, _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.lastCheckInFile?.path, file.path);
    });

    test('code 400 notRegister: repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(
        code: 400,
        flag: StatusFace.notRegister.key,
        message: 'Chưa đăng ký',
      );

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 400 notRecognize: repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(
        code: 400,
        flag: StatusFace.notRecognize.key,
      );

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 401: repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(code: 401);

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 403: repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(code: 403);

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 404: repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(code: 404);

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 0 (no internet): repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(code: 0);

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 500 (server error): repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(code: 500);

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 408 (timeout): repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(code: 408);

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });

    test('code 413 (file too large): repo was called', () async {
      fakeRepo.checkInResult = _makeCheckInResponse(code: 413);

      try {
        await controller.checkInFaceId(_makeTempFile(), _makePosition(), mockContext);
      } catch (_) {}

      expect(fakeRepo.checkInCalled, isTrue);
    });
  });

  // ── registerFace ─────────────────────────────────────────────────────────────
  group('CheckInController - registerFace (repo call verification)', () {
    test('calls repo with correct file (200 success)', () async {
      final file = _makeTempFile();
      fakeRepo.registerFaceResult = BaseResponse(code: 200, message: 'Đăng ký thành công');

      try {
        await controller.registerFace(file, mockContext);
      } catch (_) {}

      expect(fakeRepo.registerFaceCalled, isTrue);
      expect(fakeRepo.lastRegisterFile?.path, file.path);
    });

    test('code 401: registerFace was called', () async {
      fakeRepo.registerFaceResult = BaseResponse(code: 401, message: 'Unauthorized');

      try {
        await controller.registerFace(_makeTempFile(), mockContext);
      } catch (_) {}

      expect(fakeRepo.registerFaceCalled, isTrue);
    });

    test('code 403: registerFace was called', () async {
      fakeRepo.registerFaceResult = BaseResponse(code: 403);

      try {
        await controller.registerFace(_makeTempFile(), mockContext);
      } catch (_) {}

      expect(fakeRepo.registerFaceCalled, isTrue);
    });

    test('code 0 (no internet): registerFace was called', () async {
      fakeRepo.registerFaceResult = BaseResponse(code: 0);

      try {
        await controller.registerFace(_makeTempFile(), mockContext);
      } catch (_) {}

      expect(fakeRepo.registerFaceCalled, isTrue);
    });

    test('code 408 (timeout): registerFace was called', () async {
      fakeRepo.registerFaceResult = BaseResponse(code: 408);

      try {
        await controller.registerFace(_makeTempFile(), mockContext);
      } catch (_) {}

      expect(fakeRepo.registerFaceCalled, isTrue);
    });

    test('code 413 (file too large): registerFace was called', () async {
      fakeRepo.registerFaceResult = BaseResponse(code: 413);

      try {
        await controller.registerFace(_makeTempFile(), mockContext);
      } catch (_) {}

      expect(fakeRepo.registerFaceCalled, isTrue);
    });

    test('code 500 (server error): registerFace was called', () async {
      fakeRepo.registerFaceResult = BaseResponse(code: 500);

      try {
        await controller.registerFace(_makeTempFile(), mockContext);
      } catch (_) {}

      expect(fakeRepo.registerFaceCalled, isTrue);
    });
  });

  // ── StatusFace enum ──────────────────────────────────────────────────────────
  group('StatusFace enum', () {
    test('fromKey returns success for "success"', () {
      expect(StatusFace.fromKey('success'), StatusFace.success);
    });

    test('fromKey returns notRegister for "not_register"', () {
      expect(StatusFace.fromKey('not_register'), StatusFace.notRegister);
    });

    test('fromKey returns notRecognize for "not_recognize"', () {
      expect(StatusFace.fromKey('not_recognize'), StatusFace.notRecognize);
    });

    test('fromKey returns notAllow for "not_allow"', () {
      expect(StatusFace.fromKey('not_allow'), StatusFace.notAllow);
    });

    test('fromKey returns notRecognize as fallback for unknown key', () {
      expect(StatusFace.fromKey('unknown_key'), StatusFace.notRecognize);
    });

    test('each StatusFace has correct key and title', () {
      expect(StatusFace.notRegister.key, 'not_register');
      expect(StatusFace.notRecognize.key, 'not_recognize');
      expect(StatusFace.success.key, 'success');
      expect(StatusFace.notAllow.key, 'not_allow');
    });
  });

  // ── FaceRecognitionResult ────────────────────────────────────────────────────
  group('FaceRecognitionResult', () {
    test('status is correct from "success" flag', () {
      expect(FaceRecognitionResult(flag: 'success').status, StatusFace.success);
    });

    test('status is null when flag is null', () {
      expect(FaceRecognitionResult(flag: null).status, isNull);
    });

    test('status falls back to notRecognize for unknown flag', () {
      expect(FaceRecognitionResult(flag: 'garbage').status, StatusFace.notRecognize);
    });

    test('fromJson parses flag correctly', () {
      final result = FaceRecognitionResult.fromJson({'flag': 'not_register'});
      expect(result.status, StatusFace.notRegister);
    });

    test('fromJson returns null status when flag missing in json', () {
      final result = FaceRecognitionResult.fromJson({});
      expect(result.status, isNull);
    });

    test('toJson serializes flag correctly', () {
      final result = FaceRecognitionResult(flag: 'success');
      expect(result.toJson()['flag'], 'success');
    });
  });

  // ── AttendanceLocation ───────────────────────────────────────────────────────
  group('AttendanceLocation', () {
    test('fromJson parses all fields correctly', () {
      final loc = AttendanceLocation.fromJson({
        'id': 5,
        'name': 'VP Hà Nội',
        'lat': 21.0278,
        'long': 105.8342,
        'epsilon': 100.0,
      });
      expect(loc.id, 5);
      expect(loc.name, 'VP Hà Nội');
      expect(loc.lat, 21.0278);
      expect(loc.long, 105.8342);
      expect(loc.epsilon, 100.0);
    });

    test('fromJson handles string lat/long', () {
      final loc = AttendanceLocation.fromJson({
        'id': 1,
        'name': 'Test',
        'lat': '21.0278',
        'long': '105.8342',
        'epsilon': '50.0',
      });
      expect(loc.lat, closeTo(21.0278, 0.0001));
      expect(loc.long, closeTo(105.8342, 0.0001));
    });

    test('fromJson defaults to 0 for missing fields', () {
      final loc = AttendanceLocation.fromJson({});
      expect(loc.id, 0);
      expect(loc.name, '');
      expect(loc.lat, 0);
      expect(loc.long, 0);
      expect(loc.epsilon, 0);
    });

    test('toJson serializes correctly', () {
      final loc = _makeLocation(id: 3, name: 'HCM');
      final json = loc.toJson();
      expect(json['id'], 3);
      expect(json['name'], 'HCM');
      expect(json['lat'], 21.0278);
      expect(json['long'], 105.8342);
    });
  });
}
