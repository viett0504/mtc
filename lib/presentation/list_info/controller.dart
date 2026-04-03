import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/repository/blog_repo.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ListInfoController extends GetxController {
  static ListInfoController get call => Get.find();
  BlogRepository get _blogRepository => BlogRepository.call;

  final _listInfo = <Blog>[].obs;
  List<Blog> get listInfo => _listInfo;
  void setListInfo(List<Blog> list) => _listInfo.value = list;

  final _refreshController = RefreshController();
  RefreshController get refreshController => _refreshController;

  // Future getListInfo(int id) async {
  //   final result = await _blogRepository.getBlogPost(type: id);
  //   setListInfo(result.result);
  //   _refreshController.refreshCompleted();
  //   _refreshController.loadComplete();
  // }
}
