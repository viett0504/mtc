import 'package:base_getx/core/repository/repository.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  static SplashController get call => Get.find();
  UserRepository get _userRepo => UserRepository.call;

  Future<bool> checkAuthState() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _userRepo.isLogin;
  }
}
