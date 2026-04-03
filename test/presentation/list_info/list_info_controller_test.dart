import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/repository/blog_repo.dart';
import 'package:base_getx/presentation/list_info/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeBlogRepository extends Fake implements BlogRepository {}

void main() {
  late ListInfoController controller;

  setUp(() async {
    await Injection.locator.reset();
    Get.reset();
    Get.testMode = true;

    Injection.locator.registerSingleton<BlogRepository>(FakeBlogRepository());

    controller = Get.put(ListInfoController());
  });

  tearDown(() {
    Get.delete<ListInfoController>();
  });

  group('ListInfoController - Basic Tests', () {
    test('setListInfo updates observable list', () {
      final blogs = [Blog(id: 1, name: 'Blog 1')];
      controller.setListInfo(blogs);
      expect(controller.listInfo.length, 1);
      expect(controller.listInfo[0].id, 1);
    });
  });
}
