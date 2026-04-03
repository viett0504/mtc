import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/models/success/success.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/video/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeSlideRepository extends Fake implements SlideRepository {
  @override
  Future<Success<ListQuiz>> getLessonQuiz(int id) async {
    return Success(success: true, data: ListQuiz(id: id, quiz: []));
  }
  
  @override
  Future<Success<dynamic>> updateProgressVideo(int id, Map<String, dynamic> json) async {
    return Success(success: true);
  }
}

class TestVideoPageController extends VideoPageController {
  @override
  void showLoading() {}
  @override
  void dismissLoading() {}
  @override
  void showError(String message) {}
  
  @override
  void onClose() {
    // Override to avoid VideoPlayerController dispose error in unit test
  }
}

void main() {
  late VideoPageController controller;
  late FakeSlideRepository fakeSlideRepo;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    fakeSlideRepo = FakeSlideRepository();
    Injection.locator.registerSingleton<SlideRepository>(fakeSlideRepo);

    // Note: VideoPageController initializes VideoPlayerController in its constructor.
    // This might throw an error in pure unit tests due to MethodChannel.
    // We use TestVideoPageController to mitigate some issues.
    controller = Get.put(TestVideoPageController());
  });

  tearDown(() {
    Get.delete<TestVideoPageController>();
  });

  group('VideoPageController - Logic Tests', () {
    test('getLessonQuiz returns true on success', () async {
      final result = await controller.getLessonQuiz(1, false);
      expect(result, isTrue);
    });

    test('setLessonDetail updates observable', () {
      final lesson = LessonDetail(id: 1, name: 'Test Lesson');
      controller.setLessonDetail(lesson);
      expect(controller.lessonDetail?.id, 1);
    });
  });
}
