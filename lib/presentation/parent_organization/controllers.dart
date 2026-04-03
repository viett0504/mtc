import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:graphview/GraphView.dart' as graph_view;

class ParentOrganizationController extends GetxController {
  static ParentOrganizationController get call => Get.find();

  UserRepository get _userRepository => UserRepository.call;

  UserRepository get userRepo => _userRepository;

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

  Future<void> getGraphDataCustomParent(page, offset, employeeId) async {
    isLoading.value = true;

    try {
      GraphResponse? data = await _userRepository.getGraphDataCustomParent(page, offset);
      setDataGraph(data!);
    } catch (e) {
      setDataGraph(null);
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> getJobDescriptionParent(int? userId) async {
    _showLoading(mask: true);
    try {
      String? data = await _userRepository.getJobDescription(userId);
      return data;
    } catch (e) {
      return '';
    } finally {
      _dismissLoading();
    }
  }

  void _showLoading({bool mask = false}) {
    if (!Get.testMode) {
      EasyLoading.show(
        maskType: mask ? EasyLoadingMaskType.black : EasyLoadingMaskType.none,
        dismissOnTap: !mask,
      );
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  Future getUserInfo() async {
    _user.value = await _userRepository.getUserInfo();
  }
}
