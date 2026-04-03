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
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  final Rxn<User> selectedUser;
  void Function(User)? onUserSelected;
  final String? tag;
  final bool? applyToAll;

  ApproverSelectorController({
    required this.selectedUser,
    this.onUserSelected,
    this.tag,
    this.applyToAll,
  });

  @override
  void onInit() {
    super.onInit();
    _initDefaultUser();
  }

  void _initDefaultUser() async {
    if (tag == 'LevelOne') {
      final u = UserLogin.userLoginFromJson(_userRepository.userLogin);
      final defaultUser = User().copyWith(
        id: u.parentId?.id ?? 0,
        name: u.parentId?.name ?? '',
        userId: u.parentId?.uid ?? 0,
        jobId: IdName(id: 0, name: u.parentJob ?? ''),
        departmentId: IdName(id: 0, name: u.parentDepartment ?? ''),
      );
      selectedUser.value = defaultUser;
      onUserSelected?.call(defaultUser);
    } else {
      final u = UserLogin.userLoginFromJson(_userRepository.userLogin);
      final defaultUser = User().copyWith(
        id: u.directorId?.id ?? 0,
        name: u.directorId?.name ?? '',
        userId: u.directorId?.uid ?? 0,
        jobId: IdName(id: u.directorId?.id ?? -1, name: u.directorId?.job),
        departmentId: IdName(id: u.directorId?.id ?? -1, name: u.directorId?.department),
      );
      selectedUser.value = defaultUser;
      onUserSelected?.call(defaultUser);
    }
  }

  void onSearchChanged(String keyword) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (keyword.trim().isEmpty) {
        searchResults.clear();
        return;
      }
      fetchData(keyword);
    });
  }

  void fetchData(String keyword) {
    if (applyToAll ?? false) {
      fetchUsersAll(keyword);
    } else {
      fetchUsers(keyword);
    }
  }

  Future<void> fetchUsers(String keyword) async {
    try {
      final response = await _inOutRepo.listUser(keyword);
      searchResults.assignAll(response.result);
    } catch (e) {
      Get.log("Error fetching users: $e");
    }
  }

  Future<void> fetchUsersAll(String keyword) async {
    try {
      final response = await _inOutRepo.searchApproverUsers(keyword);
      searchResults.assignAll(response.result);
    } catch (e) {
      Get.log("Error fetching users: $e");
    }
  }

  void selectUser(User user) {
    selectedUser.value = user;
    searchController.clear();
    searchResults.clear();
    onUserSelected?.call(user);
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
