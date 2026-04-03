import 'dart:async';
import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/inout_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
class ApproverSelectorController extends GetxController {
  final _inOutRepo = InoutRepo.call;
  final _userRepository = UserRepository.call;

  final RxList<User> searchResults = <User>[].obs;
  final Rxn<User> selectedUser = Rxn<User>();
  final Rxn<User> userDefault = Rxn<User>();
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  // ✅ Callback này sẽ được truyền từ view cha
  void Function(User)? onUserSelected;

  ApproverSelectorController({this.onUserSelected});
  @override
  void onInit() {
    super.onInit();
    getUserDefault();
  }

  void onSearchChanged(String keyword) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (keyword.trim().isEmpty) {
        searchResults.clear();
        return;
      }
      fetchUsers(keyword);
    });
  }

  Future<void> fetchUsers(String keyword) async {
    try {
      final response = await _inOutRepo.listUser(keyword);
      searchResults.assignAll(response.result);
    } catch (e) {
      Get.log("Error fetching users: $e");
    }
  }

  void getUserDefault() async {
    final u = UserLogin.userLoginFromJson(_userRepository.userLogin);
    final defaultUser = User().copyWith(
      id: u.parentId?.id ?? 0,
      name: u.parentId?.name ?? '',
      jobId: IdName(id: 0, name: u.parentJob ?? ''),
      departmentId: IdName(id: 0, name: u.parentDepartment ?? ''),
    );

    userDefault.value = defaultUser;
    selectedUser.value = defaultUser;

    // ✅ Gọi callback nếu được gán
    if (onUserSelected != null) {
      onUserSelected!(defaultUser);
    }
  }

  void selectUser(User user) {
    selectedUser.value = user;
    searchController.clear();
    searchResults.clear();

    // ✅ Gọi callback nếu được gán
    if (onUserSelected != null) {
      onUserSelected!(user);
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
