import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/common/widget/multiline_box.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/widget_maintenance/search_user_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/label_text_field.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'assign_work_controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AssignWorkPage extends StatefulWidget {
  const AssignWorkPage({super.key});

  @override
  State<AssignWorkPage> createState() => _AssignWorkPageState();
}

class _AssignWorkPageState extends State<AssignWorkPage> {
  final RefreshController _refreshController = RefreshController();

  Future<bool?> showCancelLog() {
    return Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 22),
              SvgPicture.asset(
                Assets.images.logoWarning.path,
                width: 40,
                height: 40,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(fontSize: 17, color: Colors.black),
                    children: [
                      TextSpan(text: 'Phân công công việc chưa được lưu'),
                      TextSpan(text: '\nbạn có muốn'),
                      TextSpan(
                        text: ' hủy ',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: 'không ?'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                      ),
                      onTap: () => Get.back(result: false),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'Hủy',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFFBDBDBD),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                      width: 1, height: 58, color: const Color(0xFFE0E0E0)),
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(24),
                      ),
                      onTap: () => Get.back(result: true),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'Quay lại',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF8D4B3B),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int maintenanceId =
        ((Get.arguments is Map) ? Get.arguments['maintenanceId'] : null) ?? 0;
    return GetBuilder<AssignWorkController>(
      init: AssignWorkController(maintenanceId: maintenanceId),
      builder: (controller) {
        return WillPopScope(
          onWillPop: () async {
            final ok = await showCancelLog();
            return ok == true; // true => cho back
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFf4f6f8),
            appBar: const CustomAppBar('Phân công công việc'),
            body: Column(
              children: [
                Expanded(
                  child: SmartRefresher(
                    controller: _refreshController,
                    onRefresh: () async {
                      // await controller.fetchSystemRegistryId();
                      _refreshController.refreshCompleted();
                    },
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        color: const Color(0xFFF4F6F8),
                        child: Obx(
                          () => Column(
                            children: [
                              const SizedBox(height: 6),
                              ...List.generate(controller.tasks.length,
                                  (index) {
                                final task = controller.tasks[index];

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      LabeledTextField(
                                        label: 'Tên công việc',
                                        controller: task.nameController,
                                        hintText: 'Nhập tên công việc',
                                        onChanged: (_) =>
                                            controller.validateForm(),
                                      ),
                                      const SizedBox(height: 10),

                                      LabeledTextField(
                                        label: 'Mô tả công việc',
                                        controller: task.descriptionController,
                                        hintText: 'Nhập mô tả công việc',
                                        onChanged: (_) =>
                                            controller.validateForm(),
                                      ),

                                      const SizedBox(height: 10),

                                      // Người được phân công
                                      const Row(
                                        children: [
                                          Text(
                                            'Người được phân công',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            '*',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      SearchUserWidget(
                                        systemRegistryId:
                                            controller.systemRegistryId.value,
                                        selectedUser:
                                            task.selectedAssignee.value,
                                        onUserSelected: (u) => controller
                                            .onAssigneeSelected(index, u),
                                      ),

                                      const SizedBox(height: 10),

                                      // Trạng thái (readonly)
                                      LabeledTextField(
                                        label: 'Trạng thái',
                                        controller:
                                            TextEditingController(text: 'Mới'),
                                        hintText: 'Mới',
                                        enabled: false,
                                        isRequired: false,
                                      ),

                                      const SizedBox(height: 10),

                                      // Nút Xóa (giống hình: disabled nếu chỉ có 1 task)
                                      SizedBox(
                                        width: double.infinity,
                                        height: 44,
                                        child: ElevatedButton(
                                          onPressed: controller.tasks.length <=
                                                  1
                                              ? null
                                              : () =>
                                                  controller.removeTask(index),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFFE6E6E6),
                                            disabledBackgroundColor:
                                                const Color(0xFFE6E6E6),
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                          child: Text(
                                            'Xóa',
                                            style: TextStyle(
                                              color:
                                                  controller.tasks.length <= 1
                                                      ? const Color(0xFFBDBDBD)
                                                      : const Color(0xFF8D2929),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              DottedBorder(
                                color: const Color(0xFF8D2929),
                                strokeWidth: 1.2,
                                dashPattern: const [6, 4],
                                borderType: BorderType.RRect,
                                radius: const Radius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => controller.addTask(),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    alignment: Alignment.center,
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Thêm công việc',
                                          style: TextStyle(
                                            color: Color(0xFF8D2929),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.add,
                                            color: Color(0xFF8D2929)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // BOTTOM BAR
                Obx(
                  () => Container(
                    height: 80,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.white,
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final ok = await showCancelLog();
                              if (ok == true) Get.back();
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text(
                              'Hủy',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: (controller.isFormValid.value &&
                                    !controller.isLoading.value)
                                ? () => controller.submitAllTasks()
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: controller.isFormValid.value
                                  ? const Color(0xFF8D2929)
                                  : Colors.grey,
                              disabledBackgroundColor: Colors.grey,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: controller.isLoading.value
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Lưu',
                                    style: TextStyle(color: Colors.white),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
