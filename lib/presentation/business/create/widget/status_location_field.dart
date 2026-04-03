import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/approver/approver_model.dart';
import 'package:base_getx/core/models/business/business_v2/transport_model.dart';
import 'package:base_getx/presentation/business/create/create_job_controller.dart';
import 'package:base_getx/presentation/leave_request/widget/approver_selector_list.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StatusLocationField extends StatelessWidget {
  final CreateBusinessController controller;
  final bool? isWorkFromHome;

  const StatusLocationField({required this.controller, super.key, this.isWorkFromHome});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        !(isWorkFromHome ?? false)
            ? Column(
                children: [
                  Row(
                    children: [
                      const Text('Địa điểm công tác - đào tạo', style: TextStyles.caption),
                      Text('*', style: TextStyles.caption.copyWith(color: AppColors.redError)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  InputTextField(
                    hintText: 'Nhập địa điểm đi công tác',
                    controller: controller.locationBusinessController,
                    minLine: 3,
                    filled: true,
                    filledColor: Colors.white,
                    onChanged: (val) {},
                    validator: (text) => (text == null || text.isEmpty) ? 'Vui lòng nhập địa điểm' : null,
                  ),
                  const SizedBox(height: 16),

                  // Phương tiện
                  Row(
                    children: [
                      const Text('Phương tiện', style: TextStyles.caption),
                      Text('*', style: TextStyles.caption.copyWith(color: AppColors.redError)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.lightBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: DropdownButton<TransportModel>(
                        value: controller.selectedTransport.value,
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        borderRadius: BorderRadius.circular(16),
                        style: TextStyles.caption.copyWith(color: Colors.black),
                        items: controller.transports
                            .map(
                              (e) => DropdownMenuItem<TransportModel>(
                                value: e,
                                child: Text(
                                  e.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => controller.setTransport(value),
                        hint: const Text('Chọn phương tiện'),
                      ),
                    );
                  }),
                ],
              )
            : const SizedBox(),
        const SizedBox(height: 16),
        ..._buildSelectApprover(controller),
        const SizedBox(height: 16),
      ],
    );
  }

  List<Widget> _buildSelectApprover(CreateBusinessController controller) {
    return [
      Obx(() {
        return controller.listApprovers.isNotEmpty
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(controller.listApprovers.length, (index) {
                  final approverLevel = controller.listApprovers[index];
                  final userOptions = approverLevel.userIds ?? [];

                  final selectedUser = controller.getOrSetDefaultApprover(
                    index: index,
                    userOptions: userOptions,
                    expectedDefault: UserId(
                      id: approverLevel.userId?.id,
                      name: approverLevel.userId?.name,
                    ),
                  );
                  final approverLabel = index == 0 ? AppStrings.personalApprove : AppStrings.personalEvaluator;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              approverLabel,
                              style: TextStyles.caption,
                            ),
                            Text(
                              '*',
                              style: TextStyles.caption.copyWith(color: AppColors.redError),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ApproverDropdown(
                          userOptions: userOptions,
                          selectedUser: selectedUser,
                          onChanged: (user) {
                            controller.updateSelectedApprover(index, user);
                          },
                        ),
                      ],
                    ),
                  );
                }),
              )
            : const Align(
                alignment: Alignment.centerLeft,
                child: Text('Không có dữ liệu người duyệt'),
              );
      }),
    ];
  }
}
