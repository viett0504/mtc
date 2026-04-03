import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class TrainingController extends GetxController {
  static TrainingController get call => Get.find();
  SlideRepository get _slideRepo => SlideRepository.call;

  final refreshController = RefreshController();
  final _listCourse = RxList<CourseDetail>();
  List<CourseDetail> get listCourse => _listCourse;

  Future getListCourse() async {
    showLoading();
    _listCourse.clear();
    final result = await _slideRepo.getListCourse();
    _listCourse.addAll(result.data ?? []);
    refreshController.refreshCompleted();
    refreshController.loadComplete();
    dismissLoading();
  }

  void showLoading() => EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: true);
  void dismissLoading() => EasyLoading.dismiss();
}
