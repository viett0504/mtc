import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/core/models/work_management/views/job_dialog.dart';
import 'package:base_getx/presentation/organization/controllers.dart';
import 'package:base_getx/presentation/organization/widgets/build_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmployeeTreeView extends StatefulWidget {
  final GraphData employee;
  final bool showParent;
  final OrganizationController controller;

  final Function(int employeeId, int totalChilds, bool hasChildren, String childName, bool childIsPeer)? onEmployeeTap;

  const EmployeeTreeView({
    super.key,
    required this.employee,
    this.showParent = true,
    this.onEmployeeTap,
    required this.controller,
  });

  @override
  State<EmployeeTreeView> createState() => _EmployeeTreeViewState();
}

class _EmployeeTreeViewState extends State<EmployeeTreeView> with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    if (_isExpanded) {
      _animationController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasChildren = widget.employee.childs.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showParent) _buildParentCard(),
        if (hasChildren)
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: _buildChildrenList(),
          ),
        if (!hasChildren) _buildEmptyChildrenState(),
      ],
    );
  }

  Widget _buildParentCard() {
    final hasChildren = widget.employee.childs.isNotEmpty;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onLongPress: () {
          widget.controller.getJobDescription(widget.employee.id).then(
                (data) => {
              if (mounted)
                showJobDescriptionPopup(
                  context: context,
                  title: 'Mô tả công việc',
                  subtitle: widget.employee.name,
                  descriptions: data,
                  onPress: () {
                    Get.back();
                    ProjectTaskRequestModel model = ProjectTaskRequestModel(
                      namePersonal: widget.employee.name,
                      followWork: FollowWork.fromOtherUserWorkflow,
                      employeeId: widget.employee.id,
                    );
                    Get.toNamed(Routes.myWorkManagement, arguments: model);
                  },
                  idUser: widget.employee.id,
                ),
            },
          );
        },
        onTap: hasChildren ? _toggleExpand : null,
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.blue.withOpacity(0.08),
        highlightColor: Colors.blue.withOpacity(0.04),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Hero(
                tag: 'avatar_${widget.employee.id}',
                child: buildAvatar(
                  widget.employee.getAvatarColor(),
                  widget.employee.getInitial(),
                  size: 48,
                  onTap: () {
                    Get.toNamed(Routes.employeeProfilePage, arguments: widget.employee.id);
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.employee.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.employee.jobTitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasChildren) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFEFF6FF),
                        Color(0xFFDDD6FE),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFBFDBFE),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${widget.employee.totalSubordinates?.toInt() ?? 0}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E40AF),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 350),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF3B82F6),
                      size: 24,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyChildrenState() {
    return Container(
      margin: const EdgeInsets.only(left: 24, top: 24),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFFF59E0B),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Không có cấp dưới',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Nhân viên này không quản lý ai',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildrenList() {
    return Container(
      margin: const EdgeInsets.only(left: 24, top: 20),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.employee.childs.length,
        itemBuilder: (context, index) {
          final child = widget.employee.childs[index];
          final isLast = index == widget.employee.childs.length - 1;
          return buildChildItem(child, isLast, widget, context);
        },
      ),
    );
  }
}
