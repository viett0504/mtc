import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:base_getx/presentation/leave_request/widget/create/approvers_selector.dart';
import 'package:base_getx/presentation/leave_request/widget/create/bottom_action_buttons.dart';
import 'package:base_getx/presentation/leave_request/widget/create/date_range_selector.dart';
import 'package:base_getx/presentation/leave_request/widget/create/leave_type_selector.dart';
import 'package:base_getx/presentation/leave_request/widget/create/reason_input.dart';
import 'package:base_getx/presentation/leave_request/widget/create/status_and_time_display.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';

class CreateLeaveRequestPage extends StatefulWidget {
  const CreateLeaveRequestPage({super.key});

  @override
  State<CreateLeaveRequestPage> createState() => _CreateLeaveRequestPageState();
}

class _CreateLeaveRequestPageState extends State<CreateLeaveRequestPage> {
  final controller = LeaveRequestController.call;

  @override
  void initState() {
    super.initState();
    controller.reasonController = TextEditingController();
    controller.reasonController.addListener(controller.updateButtonState);
  }

  @override
  void dispose() {
    super.dispose();
    controller.disposeCreate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(AppStrings.createLeaveRequest),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            children: [
              DateRangeSelector(controller: controller),
              const SizedBox(height: 16),
              LeaveTypeSelector(controller: controller),
              const SizedBox(height: 16),
              StatusAndTimeDisplay(controller: controller),
              const SizedBox(height: 16),
              ApproversSelector(controller: controller),
              const SizedBox(height: 16),
              ReasonInput(controller: controller),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(controller: controller),
    );
  }
}
