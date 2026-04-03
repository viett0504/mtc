import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/models/success/success.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/training/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeSlideRepository extends Fake implements SlideRepository {
  @override
  Future<Success<List<CourseDetail>>> getListCourse() async {
    return Success(success: true, data: [CourseDetail(id: 1, name: 'Mock Course')]);
  }
}

class TestTrainingController extends TrainingController {
  @override
  void showLoading() {}
  @override
  void dismissLoading() {}
}

void main() {
  late TrainingController controller;
  late FakeSlideRepository fakeSlideRepo;

  setUp(() async {
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    fakeSlideRepo = FakeSlideRepository();
    Injection.locator.registerSingleton<SlideRepository>(fakeSlideRepo);

    controller = Get.put(TestTrainingController());
  });

  tearDown(() {
    Get.delete<TestTrainingController>();
  });

  group('TrainingController - Logic Tests', () {
    test('getListCourse updates listCourse correctly', () async {
      await controller.getListCourse();
      expect(controller.listCourse.length, 1);
      expect(controller.listCourse[0].name, 'Mock Course');
    });
  });
}
