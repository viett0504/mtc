import 'package:base_getx/common/widget/hide_key_board_on_tap.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/business/create/create_job_controller.dart';
import 'package:base_getx/presentation/business/create/widget/business_file_upload.dart';
import 'package:base_getx/presentation/business/create/widget/selectTypeField.dart';
import 'package:base_getx/presentation/business/create/widget/select_date_field.dart';
import 'package:base_getx/presentation/business/create/widget/status_location_field.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreateBusinessPage extends StatefulWidget {
  final bool? isMyRequest;
  final bool? isWorkFromHome;

  const CreateBusinessPage({super.key, this.isMyRequest, this.isWorkFromHome});

  @override
  State<CreateBusinessPage> createState() => _CreateBusinessPageState();
}

class _CreateBusinessPageState extends State<CreateBusinessPage> {
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CreateBusinessController());
    final formKey = GlobalKey<FormState>();
    return HideKeyboardWidget(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(
          (widget.isWorkFromHome ?? false) ? 'Tạo đơn làm việc tại nhà' : 'Tạo đơn công tác - đào tạo',
          onPressedBack: () {
            CustomDialog.showAlertDialog(
              context,
              title: 'Thông báo',
              content: 'Bạn có chắc chắn muốn thoát. Dữ liệu sẽ không được lưu lại!',
              positiveAction: () {
                Get.back();
                Get.back();
              },
              negativeAction: () {
                Get.back();
              },
            );
          },
        ),
        body: Form(
          key: formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SelectTypeField(
                    controller: controller,
                    isWorkFromHome: widget.isWorkFromHome,
                  ),
                  const SizedBox(height: 16),
                  SelectDateField(controller: controller),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('Thời gian', style: TextStyles.caption),
                      Text('*', style: TextStyles.caption.copyWith(color: AppColors.redError)),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: AppColors.border,
                    ),
                    child: Obx(
                      () => Text(
                          controller.timeDisplays.value.isEmpty ? 'Tổng thời gian ' : controller.timeDisplays.value,
                          style: TextStyles.caption.copyWith(
                            color: controller.timeDisplays.value.isEmpty ? const Color(0xFFA4A4A4) : Colors.black,
                          )),
                    ),
                  ),
                  const SizedBox(height: 16),
                  StatusLocationField(
                    controller: controller,
                    isWorkFromHome: widget.isWorkFromHome,
                  ),
                  const SizedBox(height: 16),
                  ReasonField(
                    controller: controller,
                    isWorkFromHome: widget.isWorkFromHome,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('Đăng tải file', style: TextStyles.caption),
                      Text('', style: TextStyles.caption.copyWith(color: AppColors.redError)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FileUploadField(
                    controller: controller,
                  )
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomActionBar(
          controller: controller,
          formKey: formKey,
        ),
      ),
    );
  }
}
