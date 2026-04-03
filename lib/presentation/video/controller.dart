import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/repository/slide_repo.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideoPageController extends GetxController {
  static VideoPageController get call => Get.find();

  SlideRepository get _slideRepo => SlideRepository.call;
  final _listQuizLesson = <Quiz>[];

  List<Quiz> get listQuizLesson => _listQuizLesson;
  final VideoPlayerController _playerController = VideoPlayerController.networkUrl(Uri());
  final _end = 1.0.obs;

  double get end => _end.value;
  final _isPlaying = false.obs;

  bool get isPlaying => _isPlaying.value;
  final _caption = ''.obs;

  String get caption => _caption.value;
  final _aspectRatio = 1.0.obs;

  double get aspectRatio => _aspectRatio.value;
  final _current = 0.0.obs;

  double get current => _current.value;

  final _lessonDetail = Rx<LessonDetail?>(null);

  LessonDetail? get lessonDetail => _lessonDetail.value;

  void setLessonDetail(LessonDetail? lesson) => _lessonDetail.value = lesson;

  void goToPage(int channelId, int slideId, bool haveAnswer) async {
    final result = await getLessonQuiz(
      slideId,
      haveAnswer,
    );
    if (!result) return;
    if (_listQuizLesson.isNotEmpty) {
      Get.toNamed(
        Routes.exam,
        arguments: {
          'channelId': channelId,
          'slideId': slideId,
          'quiz': _listQuizLesson,
        },
      );
      return;
    }
  }

  Future<void> updateProgressVideo(int id, double time) async {
    final result = _slideRepo.updateProgressVideo(id, {"video_progress": time});
  }

  Future<bool> getLessonQuiz(int id, bool haveAnswer) async {
    _listQuizLesson.clear();
    showLoading();
    final result = await _slideRepo.getLessonQuiz(id);
    final quiz = result.data?.quiz;
    final submit = result.data?.submission;
    _listQuizLesson.addAll(
      quiz?.map((e) {
            e.select = haveAnswer ? e.answers?.indexWhere((item) => item.id == e.userAnswer?.id) ?? -1 : -1;
            return e;
          }).toList() ??
          [],
    );
    if (submit != null) {
      for (final item in _listQuizLesson) {
        for (final answer in item.answers ?? []) {
          answer.select = submit.answerIds.contains(answer.id);
        }
      }
    }
    dismissLoading();
    if (result.error != null) {
      showError(result.message ?? '');
      return false;
    }
    return true;
  }

  void showLoading() => EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
  void dismissLoading() => EasyLoading.dismiss();
  void showError(String message) => EasyLoading.showError(message);

  @override
  void onClose() {
    _playerController.dispose();
    super.onClose();
  }
}
