import 'package:base_getx/config/router/app_router.dart' show Routes;
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class CourseController extends GetxController {
  static CourseController get call => Get.find();

  SlideRepository get _slideRepo => SlideRepository.call;

  final refreshController = RefreshController();
  final _listLesson = <String>[].obs;

  List<String> get listLesson => _listLesson;

  final _courseDetail = Rx<CourseDetail?>(null);

  CourseDetail? get courseDetail => _courseDetail.value;

  void setCourseDetail(CourseDetail? course) => _courseDetail.value = course;

  final _listQuiz = <Quiz>[];
  final _listQuizLesson = <Quiz>[];

  RxBool isJoined = false.obs;

  List<Quiz> get listQuiz => _listQuiz;

  List<Quiz> get listQuizLesson => _listQuiz;

  Future<void> getCourseDetail(int id) async {
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    final result = await _slideRepo.getCourseDetail(id);
    if (result.success ?? false) {
      setCourseDetail(result.data);
      isJoined.value = result.data?.userMembership?.isMember ?? false;
    }

    EasyLoading.dismiss();
  }

  Future<void> joinCourse(int id) async {
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    final result = await _slideRepo.joinCourse(id);
    if (result.success ?? false) {
      getCourseDetail(id);
    }
    EasyLoading.dismiss();
  }

  void goToPageTraining(
    int id,
  ) async {
    final result = await getLessonQuizRandom(id);
    if (!result) return;
    if (_listQuizLesson.isNotEmpty) {
      Get.toNamed(
          Routes.exam,
          arguments: {
          'channelId': id,
          'quiz': _listQuizLesson,
          },);
      return;
    }
  }

  Future<bool> getLessonQuizRandom(int id) async {
    _listQuizLesson.clear();
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    final result = await _slideRepo.getLessonQuizRandom(id);
    final quiz = result.data?.quiz;
    final submit = result.data?.submission;
    if(quiz!.isEmpty){
      EasyLoading.dismiss();
        EasyLoading.showError(result.message ?? 'Không có câu hỏi');
        return false;
    }
    _listQuizLesson.addAll(
      quiz ?? [],
    );
    if (submit != null) {
      for (final item in _listQuizLesson) {
        for (final answer in item.answers ?? []) {
          answer.select = submit.answerIds.contains(answer.id);
        }
      }
    }
    EasyLoading.dismiss();
    if (result.error != null) {
      EasyLoading.showError(result.message ?? '');
      return false;
    }
    return true;
  }

  Future<bool> getListQuiz(int id, bool haveAnswer) async {
    _listQuiz.clear();
    EasyLoading.show(
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    final result = await _slideRepo.getListQuiz(id);
    final quiz = result.data?.quiz;
    if(quiz!.isEmpty){
      EasyLoading.dismiss();
      EasyLoading.showError(result.message ?? 'Không có câu hỏi');
      return false;
    }
    _listQuiz.addAll(
      quiz.map((e) {
            e.select = haveAnswer
                ? e.answers
                        ?.indexWhere((item) => item.id == e.userAnswer?.id) ??
                    -1
                : -1;
            return e;
          }).toList() ??
          [],
    );
    EasyLoading.dismiss();
    if (result.error != null) {
      EasyLoading.showError(result.message ?? '');
      return false;
    }
    return true;
  }
}
