// Tạo file: presentation/auth/binding.dart
import 'package:get/get.dart';
import 'package:base_getx/presentation/auth/controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController());
  }
}
