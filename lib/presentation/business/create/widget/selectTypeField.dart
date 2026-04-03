import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_type.dart';
import 'package:base_getx/presentation/business/create/create_job_controller.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SelectTypeField extends StatelessWidget {
  final CreateBusinessController controller;
  final bool? isWorkFromHome;
  const SelectTypeField({required this.controller, super.key, this.isWorkFromHome});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              (isWorkFromHome ?? false) ? 'Loại làm việc tại nhà' : 'Loại công tác',
              style: TextStyles.caption,
            ),
            Text('*', style: TextStyles.caption.copyWith(color: AppColors.redError)),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() {
          final types = controller.allBusinessTripTypes;

          return Container(
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<BusinessTripType>(
              value: controller.selectedBusinessTripType.value,
              isExpanded: true,
              underline: const SizedBox.shrink(),
              borderRadius: BorderRadius.circular(16),
              style: TextStyles.caption.copyWith(color: Colors.black),
              items: types
                  .map(
                    (e) => DropdownMenuItem<BusinessTripType>(
                      value: e,
                      child: Text(
                        e.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.text14,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (type) {
                if (type != null) controller.setBusinessTripType(type);
              },
              hint: const Text('Chọn loại'),
            ),
          );
        }),
      ],
    );
  }
}

class ReasonField extends StatelessWidget {
  final CreateBusinessController controller;
  final bool? isWorkFromHome;
  const ReasonField({required this.controller, super.key, this.isWorkFromHome});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              (isWorkFromHome ?? false) ? 'Lý do làm việc tại nhà' : 'Lý do công tác - đào tạo',
              style: TextStyles.caption,
            ),
            Text('*', style: TextStyles.caption.copyWith(color: AppColors.redError)),
          ],
        ),
        const SizedBox(height: 8),
        InputTextField(
          hintText: (isWorkFromHome ?? false) ? 'Nhập lý do làm việc tại nhà' : 'Nhập lý do đi công tác',
          controller: controller.reasonController,
          minLine: 5,
          filled: true,
          filledColor: Colors.white,
          onChanged: (val) {},
          validator: (text) => (text == null || text.isEmpty) ? 'Vui lòng nhập lý do' : null,
        ),
      ],
    );
  }
}

class BottomActionBar extends StatelessWidget {
  final CreateBusinessController controller;
  final GlobalKey<FormState> formKey;
  const BottomActionBar({required this.controller, required this.formKey, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 1,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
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
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.redError),
                ),
                child: Text(
                  'Huỷ',
                  textAlign: TextAlign.center,
                  style: TextStyles.caption.copyWith(color: AppColors.redError),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: InkWell(
              onTap: () async {
                if (formKey.currentState!.validate()) {
                  final result = await controller.createBusiness();
                  // if (result) {
                  //   Get.back(result: true);
                  // }
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Gửi',
                  textAlign: TextAlign.center,
                  style: TextStyles.caption.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
