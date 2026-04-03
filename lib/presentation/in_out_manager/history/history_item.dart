import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';

class HistoryIem extends StatelessWidget {
  final MyInOutRequest request;
  const HistoryIem({super.key, required this.request});

  Widget _buildStateList() {
    final textColor = switch (request.stateList) {
      StateList.confirm => const Color(0xFFDEA500),
      StateList.approved => const Color(0xFF38761D),
      StateList.refused => const Color(0xFFF04438),
      StateList.cancel => const Color(0xFF999999),
    };

    final background = switch (request.stateList) {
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
          style: TextStyles.title2.copyWith(color: textColor)
      ),
    );
  }

  Widget _buildContent(String title, String contentLeft, String contentRight, {String? subContentLeft}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyles.bodyText),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(contentLeft, style: TextStyles.caption2),
            Text(contentRight, style: TextStyles.caption2),
          ],
        ),
        if (subContentLeft != null && subContentLeft.isNotEmpty == true)
          Text(subContentLeft, style: TextStyles.caption2),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(16))
      ),
      padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(request.date.fullDayNameTimeFormat(), style: TextStyles.bodyText),
              _buildStateList(),
            ],
          ),
          const Divider(color: AppColors.border),
          _buildContent('Nhân viên yêu cầu', request.employeeId.name,
            request.employeeId.jobTitle,
            subContentLeft: request.employeeId.code,),
          _buildContent('Người ${request.stateList.title}', request.employeeId.name,
            request.employeeId.jobTitle,
            subContentLeft: request.employeeId.code,),
          const Divider(color: AppColors.border),
          _buildContent('Giờ kế hoạch', 'Bắt đầu: ${request.validCheckin.fullHour()}', 'Kết thúc: ${request.validCheckout.fullHour()}'),
          const Divider(color: AppColors.border),
          _buildContent('Giờ thực tế', 'Bắt đầu: ${request.actualCheckIn.fullHour()}', 'Kết thúc: ${request.actualCheckOut.fullHour()}'),
          const Divider(color: AppColors.border),
          _buildContent('Giờ sửa', 'Bắt đầu: ${request.requestCheckin.fullHour()}', 'Kết thúc: ${request.requestCheckout.fullHour()}'),
          const Divider(color: AppColors.border),
          _buildContent('Lý do sửa', request.title, ''),
        ],
      ),
    );
  }

}