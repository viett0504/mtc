import 'package:base_getx/presentation/organization/widgets/build_widgets.dart';
import 'package:base_getx/presentation/organization/widgets/employee_tree_screen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/presentation/organization/controllers.dart';
import 'package:base_getx/presentation/parent_organization/widgets/no_permission_dialog.dart';
import 'package:base_getx/utils/widgets/organization_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrganizationPage extends StatefulWidget {
  final int employeeId;
  final int totalChilds;
  final String childName;

  const OrganizationPage({super.key, required this.employeeId, required this.totalChilds, required this.childName});

  @override
  State createState() => _OrganizationPageState();
}

class _OrganizationPageState extends State<OrganizationPage> {
  late final OrganizationController _controller;
  final List<int?> _navigationHistory = [null];
  final List<String?> _navigationHistoryTitle = [null];

  int _currentIndex = 0;
  final ScrollController _scrollController = ScrollController();

  final int _currentPage = 1;
  final bool _isLoadingMore = false;
  final bool _hasMoreData = true;

  String titleAppBar = "";

  @override
  void initState() {
    _controller = OrganizationController();

    if (Get.isRegistered<OrganizationController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getGraphDataCustom(1, 0, widget.employeeId);
    super.initState();

    _scrollController.addListener(_onScroll);

    setState(() {
      titleAppBar = widget.childName;
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreData();
    }
  }

  Future<void> _loadMoreData() async {
    final employeeId = _navigationHistory[_currentIndex];
  }

  void _navigateToEmployee(int employeeId, int totalChilds, bool hasChildren, String childName, bool childIsPeer) {
    if (childIsPeer) {
      if (totalChilds == 0) {
        showNoPermissionDialog(
          context,
          message: 'Không có nhân viên cấp dưới!',
          confirmText: 'Xác nhận',
          onConfirm: () {},
        );
      } else {
        if (_currentIndex < _navigationHistory.length - 1) {
          _navigationHistory.removeRange(_currentIndex + 1, _navigationHistory.length);
        }
        if (_currentIndex < _navigationHistoryTitle.length - 1) {
          _navigationHistoryTitle.removeRange(_currentIndex + 1, _navigationHistoryTitle.length);
        }
        _navigationHistory.add(employeeId);
        _navigationHistoryTitle.add(childName);
        _currentIndex++;
        _controller.getGraphDataCustom(1, 0, employeeId);

        setState(() {
          titleAppBar = childName;
        });
      }
    } else {
      showNoPermissionDialog(context);
    }
  }

  void _navigateBack() {
    if (_currentIndex > 0) {
      _currentIndex--;
      final previousId = _navigationHistory[_currentIndex];
      final previousTilte = _navigationHistoryTitle[_currentIndex];

      if (previousId == null) {
        _controller.getGraphDataCustom(1, 0, widget.employeeId);
        setState(() {
          titleAppBar = widget.childName;
        });
      } else {
        _controller.getGraphDataCustom(1, 0, previousId);
        setState(() {
          titleAppBar = previousTilte!;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool get _canGoBack => _currentIndex > 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: OrganizationAppBar(
        canGoBack: _canGoBack,
        onBack: () => Navigator.pop(context),
        titleAppBar: titleAppBar,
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
        return buildEmptyState();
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

  Widget _buildBodyWithBackButton(GraphData employeeData) {
    return Stack(
      children: [
        EmployeeTreeScreen(
          employeeData: employeeData,
          onEmployeeTap: _navigateToEmployee,
          controller: _controller,
          scrollController: _scrollController,
        ),
        if (_canGoBack)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                constraints: const BoxConstraints(maxWidth: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _navigateBack,
                    borderRadius: BorderRadius.circular(30),
                    splashColor: Colors.white.withValues(alpha: 0.3),
                    highlightColor: Colors.white.withValues(alpha: 0.1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withValues(alpha: 0.85),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Quay lại',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
