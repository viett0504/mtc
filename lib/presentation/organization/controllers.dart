import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:graphview/GraphView.dart' as graph_view;

class OrganizationController extends GetxController {
  static OrganizationController get call => Get.find();

  UserRepository get _userRepository => UserRepository.call;

  final graph = graph_view.Graph()..isTree = true;

  final _user = User().obs;

  User get user => _user.value;

  final Rx<GraphResponse?> _dataGraph = Rx<GraphResponse?>(null);

  GraphResponse? get dataGraph => _dataGraph.value;

  void setDataGraph(GraphResponse? value) {
    _dataGraph.value = value;
  }

  final RxList<GraphData> listData = <GraphData>[].obs;

  final isLoading = true.obs;

  void setListData(List<GraphData>? lst) {
    listData.value = lst ?? [];
  }

  Future<void> getGraphDataCustom(page, offset, employeeId) async {
    isLoading.value = true;

    try {
      GraphResponse? data = await _userRepository.getGraphDataCustom(page, offset, employeeId);
      setDataGraph(data!);
    } catch (e) {
      setDataGraph(null);
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> getJobDescription(int? userId) async {
    try {
      if (!Get.testMode) {
        EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
      }
      String? data = await _userRepository.getJobDescription(userId);
      return data;
    } catch (e) {
      EasyLoading.dismiss();
    }
    return '';
  }

  Future getUserInfo() async {
    _user.value = await _userRepository.getUserInfo();
  }
}
