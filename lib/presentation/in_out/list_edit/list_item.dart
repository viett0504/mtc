import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/presentation/in_out/list_edit/list_edit_view.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditItem extends StatelessWidget {
  final InOutRequest request;
  const EditItem({super.key, required this.request});

  Widget _buildStateList() {
    final textColor = switch (request.stateList) {
      //   StateList.draft => const Color(0xFF666666),
      StateList.confirm => const Color(0xFFDEA500),
      StateList.approved => const Color(0xFF38761D),
      StateList.refused => const Color(0xFFF04438),
      StateList.cancel => const Color(0xFF999999),
    };

    final background = switch (request.stateList) {
      //   StateList.draft => const Color(0xFFE0E0E0),
      StateList.confirm => const Color(0xFFFFE599),
      StateList.approved => const Color(0xFFB0E799),
      StateList.refused => const Color(0xFFFEECEB),
      StateList.cancel => const Color(0xFFECECEC),
    };

    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        request.stateList.title,
        style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600, color: textColor),
      ),
    );
  }

  Widget _buildContent(String title, Widget content, {bool? visibility}) => Visibility(
        visible: visibility ?? true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Divider(color: AppColors.border),
            ),
            Text(title, style: TextStyles.bodyText.copyWith(fontSize: 14)),
            const SizedBox(height: 4),
            content,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(request.requestCheckin.fullDayNameTime(), style: TextStyles.bodyText.copyWith(fontSize: 14)),
              _buildStateList(),
            ],
          ),
          _buildContent(
            'Nhân viên yêu cầu',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.employeeId.name ?? '',
                        style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                    Text(request.employeeId.id.toString(),
                        style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                  ],
                ),
                Text('Nhân viên', style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          _buildContent(
            // visibility: request.stateList != StateList.draft,
            'Người duyệt',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nguyễn Văn B', style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                    Text('NV6368', style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                  ],
                ),
                Text('Trưởng phòng', style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          _buildContent(
            'Giờ kế hoạch',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Bắt đầu: ${request.attendanceId.validCheckIn.fullHour()}',
                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                Text('Kết thúc: ${request.attendanceId.validCheckOut.fullHour()}',
                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          _buildContent(
            'Giờ thực tế',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Bắt đầu: ${request.actualCheckIn.fullHour()}',
                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                Text('Kết thúc: ${request.actualCheckOut.fullHour()}',
                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          _buildContent(
            'Giờ sửa',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Bắt đầu: ${request.requestCheckin.fullHour()}',
                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                Text('Kết thúc: ${request.requestCheckout.fullHour()}',
                    style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          _buildContent(
            'Lí do sửa',
            Text(
              request.description ?? '',
              style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          _buildContent(
            visibility: request.stateList == StateList.refused,
            'Lí do từ chối',
            Text(
              'Lorem ipsum dolor sit amet, consectetur dipng elit',
              style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500, color: AppColors.redError),
            ),
          ),
          //_buildAction(),
        ],
      ),
    );
  }
}
