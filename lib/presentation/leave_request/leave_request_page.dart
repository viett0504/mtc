import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/leave_type/dropdown_option.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/presentation/leave_request/widget/leave_request_header.dart';
import 'package:base_getx/presentation/leave_request/widget/leave_request_list.dart';
import 'package:base_getx/presentation/leave_request/widget/leave_request_summary.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LeaveRequestPage extends StatefulWidget {
  final bool isMyRequest;

  const LeaveRequestPage({super.key, this.isMyRequest = true});

  @override
  State<LeaveRequestPage> createState() => _LeaveRequestPageState();
}

class _LeaveRequestPageState extends State<LeaveRequestPage> {
  late final LeaveRequestController _controller;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    _controller = LeaveRequestController();

    if (Get.isRegistered<LeaveRequestController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }

    _controller.options.value = widget.isMyRequest
        ? LeaveState.values.map((e) => DropdownOption(title: e.title, value: e)).toList()
        : ManagerLeaveState.values.map((e) => DropdownOption(title: e.title, value: e)).toList();

    _controller.updateStateLeave(widget.isMyRequest);
    _controller.setSelectedStartDate(DateTime.now().subtract(const Duration(days: 30)));
    _controller.setSelectedEndDate(DateTime.now().add(const Duration(days: 7)));
    _controller.getLeaveBalance();
    _controller.getLeaveList(widget.isMyRequest, isRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        AppStrings.leaveRequest,
        actions: [
          IconButton(
            onPressed: _handleAddLeaveRequest,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LeaveRequestList(
          controller: _controller,
          isMyRequest: widget.isMyRequest,
        ),
      ),
    );
  }

  void _handleAddLeaveRequest() {
    Get.toNamed(Routes.createLeaveRequest)?.then((value) {
      if (value == true) {
        _controller.getLeaveList(widget.isMyRequest, isRefresh: true);
      }
    });
  }
}
