import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/approve_selector_page.dart';
import 'package:base_getx/presentation/in_out/in_out_controller.dart';
import 'package:base_getx/presentation/in_out/hour_edit/image_upload_widget.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InOutEditItem extends StatelessWidget {
  final InOut inOut;
  final String? typeCheckIn;
  final Function()? onTap;

  const InOutEditItem({super.key, this.onTap, required this.inOut, this.typeCheckIn});

  @override
  Widget build(BuildContext context) {
    final controller = InOutController.call;

    // Text constants
    const planTimeText = 'Giờ kế hoạch';
    const actualTimeText = 'Giờ thực tế';
    const editTimeText = 'Giờ sửa';
    const startText = 'Bắt đầu: ';
    const endText = 'Kết thúc: ';
    const selectTimeText = 'Chọn giờ bắt đầu';
    const reasonText = 'Lý do sửa';
    const reasonHintText = 'Nhập lý do sửa';
    const reasonValidationText = 'Vui lòng nhập lý do';

    final checkInOutText = typeCheckIn == 'check_in' ? 'Giờ vào thực tế ' : 'Giờ ra thực tế';
    final bodyTextStyle = TextStyles.bodyText.copyWith(fontSize: 14);
    final captionBoldStyle = TextStyles.caption.copyWith(fontWeight: FontWeight.w500);
    final headerStyle = TextStyles.bodyText.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: AppColors.primary,
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(inOut.date.fullDayNameTimeFormat(), style: headerStyle),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Divider(color: AppColors.border),
          ),

          // Giờ kế hoạch
          Text(planTimeText, style: bodyTextStyle),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$startText${inOut.validCheckIn.fullHour2()}', style: captionBoldStyle),
              Text('$endText${inOut.validCheckOut.fullHour2()}', style: captionBoldStyle),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Divider(color: AppColors.border),
          ),

          // Giờ thực tế
          Text(actualTimeText, style: bodyTextStyle),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$startText${inOut.checkIn.fullHour2()}', style: captionBoldStyle),
              Text('$endText${inOut.checkOut.fullHour2()}', style: captionBoldStyle),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Divider(color: AppColors.border),
          ),

          // Giờ sửa
          Text(editTimeText, style: bodyTextStyle),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(0.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(checkInOutText, style: captionBoldStyle),
                      ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Obx(
                              () => Text(
                                controller.dateTime.dayMonthYear(),
                                style: TextStyles.caption.copyWith(color: Colors.black.withValues(alpha: .6)),
                              ),
                            ),
                            Icon(Icons.calendar_month_outlined, color: Colors.black.withValues(alpha: .6)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                width: 12,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(0.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('', style: captionBoldStyle),
                      ElevatedButton(
                        onPressed: () async {
                          final dateTime = await CustomDialog.showTimePickerDialog(
                            context,
                            initDate: inOut.validCheckIn.toDateTimeAll(),
                            title: selectTimeText,
                          );
                          if (dateTime != null) {
                            final startDate = controller.dateTime.copyWith(
                              hour: dateTime.hour,
                              minute: dateTime.minute,
                            );
                            controller.setDateTimeHour(startDate);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Obx(
                              () => Text(
                                controller.dateTime.hourMinute(),
                                style: TextStyles.caption.copyWith(color: Colors.black),
                              ),
                            ),
                            const Icon(Icons.calendar_month_outlined),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Divider(color: AppColors.border),
          ),

          ApproveSelectorPage(
            onUserSelected: (user) => controller.userParentId.value = user,
          ),
          RichText(
            text: TextSpan(
              text: reasonText,
              style: TextStyles.caption.copyWith(
                fontSize: 14,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: '*',
                  style: TextStyles.caption.copyWith(
                    fontSize: 14,
                    color: AppColors.redError,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          InputTextField(
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            hintText: reasonHintText,
            controller: controller.reasonController,
            validator: (text) => (text == null || text.isEmpty) ? reasonValidationText : null,
          ),
          const SizedBox(height: 8),
          ImageUploadBox(images: controller.images),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Divider(color: AppColors.border),
          ),
        ],
      ),
    );
  }
}
