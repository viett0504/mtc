import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/presentation/parent_organization/controllers.dart';
import 'package:base_getx/presentation/parent_organization/widgets/employee_tree_screen.dart';
import 'package:base_getx/presentation/parent_organization/widgets/no_permission_dialog.dart';
import 'package:base_getx/utils/widgets/organization_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ParentOrganizationPage extends StatefulWidget {
  const ParentOrganizationPage({super.key});

  @override
  State<ParentOrganizationPage> createState() => _ParentOrganizationPageState();
}

class _ParentOrganizationPageState extends State<ParentOrganizationPage> {
  late final ParentOrganizationController _controller;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    _controller = ParentOrganizationController();

    if (Get.isRegistered<ParentOrganizationController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getGraphDataCustomParent(1, 0, null);
    super.initState();

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreData();
    }
  }

  Future<void> _loadMoreData() async {}

  void _navigateToEmployee(int employeeId, int totalChilds, bool hasChildren, String childName) {
    if (hasChildren) {
      showNoPermissionDialog(context);
    } else {
      if (totalChilds > 0) {
        //Chuyển đến màn hình con
        Get.toNamed(
          Routes.organization,
          arguments: {
            "employeeId": employeeId,
            "totalChilds": totalChilds,
            "childName": childName,
          },
        );
      } else {
        showNoPermissionDialog(
          context,
          message: 'Không có nhân viên cấp dưới!',
          confirmText: 'Xác nhận',
          onConfirm: () {},
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: OrganizationAppBar(
        canGoBack: false,
        onBack: () => Navigator.pop(context),
      ),
      body: _buildGraph(),
    );
  }

  Widget _buildGraph() {
    return Obx(() {
      if (_controller.isLoading.value) {
        return _buildLoadingState();
      }

      final data = _controller.dataGraph?.data;
      if (data == null) {
        return _buildEmptyState();
      }

      if (data.childs.isEmpty && data.parent != null) {
        final currentAsChild = GraphData(
          id: data.id,
          name: data.name,
          jobTitle: data.jobTitle,
          departmentId: data.departmentId,
          departmentName: data.departmentName,
          parent: null,
          childs: [],
          totalChilds: 0,
        );

        final parentWithChild = GraphData(
          id: data.parent!.id,
          name: data.parent!.name,
          jobTitle: data.parent!.jobTitle,
          departmentId: data.parent!.departmentId,
          departmentName: data.parent!.departmentName,
          parent: data.parent!.parent,
          childs: [currentAsChild],
        );

        return _buildBodyWithBackButton(parentWithChild);
      }

      return _buildBodyWithBackButton(data);
    });
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF3B82F6).withValues(alpha: 0.2),
                  const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                ],
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Đang tải sơ đồ tổ chức...',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vui lòng chờ',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Text(
              'Không có dữ liệu',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sơ đồ tổ chức hiện không có dữ liệu để hiển thị',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyWithBackButton(GraphData employeeData) {
    return Stack(
      children: [
        EmployeeTreeScreen(
          employeeData: employeeData,
          onEmployeeTap: _navigateToEmployee,
          controller: _controller,
          scrollController: _scrollController,
        ),
      ],
    );
  }
}
