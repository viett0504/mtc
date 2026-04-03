import 'package:base_getx/core/repository/slide_repo.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ExamController extends GetxController {
  static ExamController get call => Get.find();

  SlideRepository get _slideRepo => SlideRepository.call;

  Future<bool> submitQuiz(
      {required int channelId, int? slideId, List<int>? answer}) async {
    if (EasyLoading.instance.w != null) {
      EasyLoading.show(
        maskType: EasyLoadingMaskType.black,
        dismissOnTap: false,
      );
    }
    final result = await _slideRepo.submitQuiz(
      channelId: channelId,
      slideId: slideId ?? 0,
      answer: answer ?? [],
    );
    if (EasyLoading.instance.w != null) EasyLoading.dismiss();
    if (result.result.success == false) {
      if (EasyLoading.instance.w != null) {
        EasyLoading.showError(result.result.message ?? '');
      }
      return false;
    }
    return true;
  }
}
