import 'dart:convert';
import 'dart:typed_data';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:graphview/GraphView.dart' as graph_view;

class ProfileController extends GetxController {
  static ProfileController get call => Get.find();

  UserRepository get _userRepository => UserRepository.call;

  final graph = graph_view.Graph()..isTree = true;

  final _user = User().obs;

  User get user => _user.value;
  final userImgBytes = Rxn<Uint8List>();

//   final Rx<GraphData?> _dataGraph = Rx<GraphData?>(null);

//   GraphData? get dataGraph => _dataGraph.value;

//   void setDataGraph(GraphData value) {
//     _dataGraph.value = value;
//   }

  final Rx<bool> _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  void setIsLoading(bool value) {
    _isLoading.value = value;
  }

  final RxList<GraphData> listData = <GraphData>[].obs;

  void setListData(List<GraphData>? lst) {
    listData.value = lst ?? [];
  }

//   Future<void> getGraphData() async {
//     setIsLoading(true);
//     try {
//       EasyLoading.show(
//           maskType: EasyLoadingMaskType.black, dismissOnTap: false);
//       GraphData? data = await _userRepository.getGraphData();
//       setDataGraph(data!);
//       Future.delayed(Duration(milliseconds: 300), () {
//         setIsLoading(false);
//       });
//     } catch (e) {
//       EasyLoading.dismiss();
//       setIsLoading(false);
//     }
//   }

  Future<String?> getJobDescription(int? userId) async {
    try {
      showLoading();
      String? data = await _userRepository.getJobDescription(userId);
      dismissLoading();
      return data;
    } catch (e) {
      dismissLoading();
    }
    return '';
  }

  void showLoading() => EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
  void dismissLoading() => EasyLoading.dismiss();

  Future getUserInfo() async {
    final fetchedUser = await _userRepository.getUserInfo();
    _user.value = fetchedUser;

    if (fetchedUser.image1920 != null && fetchedUser.image1920!.isNotEmpty) {
      try {
        userImgBytes.value = base64Decode(fetchedUser.image1920!);
      } catch (e) {
        userImgBytes.value = null;
      }
    } else {
      userImgBytes.value = null;
    }
  }
}
