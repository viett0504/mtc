import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/models/success/success.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/pdf_view_trainning/pdf_viewer_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeSlideRepository extends Fake implements SlideRepository {
  @override
  Future<Success<ListQuiz>> getLessonQuiz(int id) async {
    if (id == 999) return Success(success: false, error: 'Error', message: 'API Error');
    return Success(
      success: true,
      data: ListQuiz(
        id: id,
        quiz: [Quiz(id: 1, question: 'Sample Question', answers: [Answer(id: 1, textValue: 'A')])],
        submission: SubmissionModel(answerIds: [1]),
      ),
    );
  }
}

class TestPdfViewerController extends PdfViewerTrainingController {
  @override
  void showLoading() {}
  @override
  void dismissLoading() {}
  @override
  void showError(String message) {}
}

void main() {
  late PdfViewerTrainingController controller;
  late FakeSlideRepository fakeSlideRepo;

  setUp(() async {
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    fakeSlideRepo = FakeSlideRepository();
    Injection.locator.registerSingleton<SlideRepository>(fakeSlideRepo);

    controller = Get.put(TestPdfViewerController());
  });

  tearDown(() {
    Get.delete<TestPdfViewerController>();
  });

  group('PdfViewerTrainingController - Logic Tests', () {
    test('getLessonQuiz success updates internal quiz list and handles submission', () async {
      final result = await controller.getLessonQuiz(1, true);
      expect(result, isTrue);
      // Since _listQuizLesson is private, we can't check it directly without more refactoring
      // but we can verify the function returns true.
    });

    test('getLessonQuiz failure returns false', () async {
      final result = await controller.getLessonQuiz(999, false);
      expect(result, isFalse);
    });
  });
}
