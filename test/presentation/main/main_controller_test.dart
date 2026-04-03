import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/image_face/face_response.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/face_image_repository.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeFaceImageRepository extends Fake implements FaceImageRepository {
  bool faceImageCalled = false;
  
  @override
  Future<FaceRegistrationResponse?> faceImage() async {
    faceImageCalled = true;
    return FaceRegistrationResponse(
      code: 200,
      message: 'ok',
      data: FaceData(imageUrl: '', faceIdRegistered: true),
    );
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  String get userImg => 'https://example.com/img.png';
  
  @override
  Future<UserCheckChangePassword> getUserInfoCheckChangePassword() async {
    return UserCheckChangePassword(
      userIdGraphData: UserIdGraphData(
        mustChangePassword: false,
        lockChangePasswordTime: '2024-12-31',
      ),
    );
  }
}

// ==================== TEST SUITE ====================

void main() {
  late MainController controller;
  late FakeFaceImageRepository fakeFaceRepo;
  late FakeUserRepository fakeUserRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    
    fakeFaceRepo = FakeFaceImageRepository();
    fakeUserRepo = FakeUserRepository();

    if (Injection.locator.isRegistered<FaceImageRepository>()) {
      Injection.locator.unregister<FaceImageRepository>();
    }
    Injection.locator.registerSingleton<FaceImageRepository>(fakeFaceRepo);

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(MainController());
  });

  tearDown(() {
    Get.reset();
  });

  group('MainController - Initialization & State', () {
    test('Initializes with data', () async {
      // Initialization happens in onInit (which Get.put calls) 
      // but it's async, so we might need to wait or trigger it.
      // The _initializeApp is called in onInit.
      
      // Wait for async tasks to finish
      await Future.delayed(Duration(milliseconds: 100));
      
      expect(fakeFaceRepo.faceImageCalled, isTrue);
      expect(controller.userImg, 'https://example.com/img.png');
      expect(controller.isLoadingInitialData.value, isFalse);
    });

    test('navigateTo updates index', () {
      controller.navigateTo(1);
      expect(controller.index, 1);
    });

    test('refreshAllData re-fetches data', () async {
      fakeFaceRepo.faceImageCalled = false;
      await controller.refreshAllData();
      expect(fakeFaceRepo.faceImageCalled, isTrue);
    });
  });
}
