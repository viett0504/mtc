import 'package:base_getx/common/widget/common_date_range_picker_widget.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/leave_type/dropdown_option.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LeaveRequestHeader extends StatelessWidget {
  final LeaveRequestController controller;
  final bool isMyRequest;

  const LeaveRequestHeader({
    super.key,
    required this.controller,
    required this.isMyRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Row(
        children: [
          // Bộ lọc Khoảng thời gian
          Expanded(
            child: CommonDateRangePicker(
              initialStartDate: controller.selectedStartDate ?? DateTime.now(),
              initialEndDate: controller.selectedEndDate ?? DateTime.now(),
              onDateChanged: (start, end) {
                controller.setSelectedStartDate(start);
                controller.setSelectedEndDate(end);
                controller.getLeaveList(isMyRequest, isRefresh: true);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
                height: 48, // Chiều cao cố định
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12), // Đồng bộ với BusinessPage
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    // Thêm shadow
                    BoxShadow(
                      color: Color(0xffd2d2d2),
                      blurRadius: 0.5,
                      spreadRadius: 0.0,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                ),
                child: Obx(()
                => DropdownButtonHideUnderline(
                  child: DropdownButton<DropdownOption>(
                    value: controller.selectedOption.value,
                    icon: Container(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                    ),
                    isExpanded: true,
                    style: TextStyles.caption.copyWith(
                      color: Colors.black,
                      fontSize: 14, // Font size cố định
                    ),
                    isDense: true,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    selectedItemBuilder: (BuildContext context) {
                      return controller.options.map<Widget>((DropdownOption option) {
                        return Container(
                          height: 48,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 4.0),
                          child: Text(
                            option.title,
                            style: TextStyles.caption.copyWith(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList();
                    },
                    items: controller.options.map((DropdownOption option) {
                      //Danh sách bộ lọc
                      return DropdownMenuItem<DropdownOption>(
                        value: option,
                        // Thêm padding cho items trong dropdown
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          height: 48, // Chiều cao cố định cho thẳng hàng
                          child: Row(
                            children: [
                              // Icon check với width cố định
                              SizedBox(
                                width: 24,
                                child: Obx(
                                      () => controller.selectedOption.value == option
                                      ? const Icon(
                                    Icons.check_circle,
                                    color: AppColors.primary,
                                    size: 20,
                                  )
                                      : const SizedBox(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Text với padding left
                              Expanded(
                                child: Text(
                                  option.title,
                                  style: TextStyles.caption.copyWith(
                                    color: Colors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (option) {
                      if (option == null) return;
                      controller.selectedOption.value = option;

                      if (isMyRequest) {
                        final selected = option.value as LeaveState;
                        controller.setStateList(selected);
                      } else {
                        final selected = option.value as ManagerLeaveState;
                        controller.setStateManagerList(selected);
                      }
                      controller.getLeaveList(
                        isMyRequest,
                        isRefresh: true,
                      );
                    },
                  ),
                ),
                )
            ),
          ),
        ],
      ),
    );
  }
}
