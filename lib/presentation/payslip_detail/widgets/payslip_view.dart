import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/app_text.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/payslip_detail/controller.dart';
import 'package:base_getx/utils/extensions/num_extension.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PayslipView extends StatefulWidget {
  final int? id;

  const PayslipView({super.key, this.id});

  @override
  State<PayslipView> createState() => _PayslipViewState();
}

class _PayslipViewState extends State<PayslipView> {
  late final PayslipDetailController _controller;

  @override
  void initState() {
    _controller = PayslipDetailController();
    if (Get.isRegistered<PayslipDetailController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    super.initState();
    _controller.getPaySlip(widget.id ?? 0);
  }

  Widget _buildCollapseTitle(String title, List<Widget> children,
          {bool initExpand = false}) =>
      ExpansionTile(
        title: Text(
          title,
          style: TextStyles.caption,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedBackgroundColor: Colors.white,
        collapsedShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        collapsedIconColor: Colors.black,
        initiallyExpanded: initExpand,
        iconColor: Colors.black,
        childrenPadding: const EdgeInsets.only(left: 8, right: 8),
        children: children,
      );

  Widget _buildInfoSection(List<(String, String)> infos,
          {bool highlightLast = false}) =>
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          children: infos.mapIndexed((index, element) {
            final highlight = (index == infos.length - 1 && highlightLast);
            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        element.$1,
                        style: TextStyles.bodyText.copyWith(
                            fontSize: 14,
                            color:
                                highlight ? AppColors.primary : Colors.black),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      element.$2,
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: highlight ? AppColors.primary : Colors.black,
                      ),
                    ),
                  ],
                ),
                if (index < infos.length - 1)
                  const Divider(color: AppColors.border)
              ],
            );
          }).toList(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ListTile(
              //   title: Obx(
              //     () => Text(_controller.dateTime.monthYearText(),
              //         style: TextStyles.title, textAlign: TextAlign.center),
              //   ),
              //   trailing: const Icon(Icons.calendar_month_outlined,
              //       color: AppColors.primary, size: 18),
              //   shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(16)),
              //   dense: true,
              //   tileColor: Colors.white,
              //   onTap: () async {
              //     final dateTime =
              //         await CustomDialog.showMonthPickerDialog(context);
              //     if (dateTime != null) {
              //       _controller.setDateTime(dateTime);
              //     }
              //   },
              // ),
              const SizedBox(height: 8),
              _buildCollapseTitle(initExpand: true, 'Thông tin công', [
                const Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Divider(color: AppColors.border),
                ),
                Obx(
                  () => _buildInfoSection(
                    [
                      (
                        AppStrings.fromDate,
                        _controller.payslipDetail.value?.dateFrom ?? ''
                      ),
                      (
                        AppStrings.toDate,
                        _controller.payslipDetail.value?.dateTo ?? ''
                      ),
                      (
                        AppStrings.standardMeasure,
                        _controller.payslipDetail.value?.dutyWorkingDays
                                .toPrecision(2)
                                .toString() ??
                            ''
                      ),
                      (
                        AppStrings.practicalWork,
                        _controller.payslipDetail.value?.workedDays
                                .toPrecision(2)
                                .toString() ??
                            ''
                      ),
                    ],
                  ),
                ),
                // _buildInfoSection([
                //   ('Công chuẩn', '23')
                // ], highlightLast: true),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Divider(color: AppColors.border),
                ),
                Text(
                  'Chi tiết thu nhập trên HĐLĐ',
                  style:
                      TextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => _buildInfoSection(
                    (_controller.payslipDetail.value?.lineIds ?? [])
                        .map(
                          (e) => (e.name, (e.total ?? 0).toCurrencyStr()),
                        )
                        .toList(),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Divider(color: AppColors.border),
                ),
                // const SizedBox(height: 8),
                // _buildInfoSection([
                //   ('Công làm thực tế', '23'),
                //   ('Số ngày nghỉ hưởng lương', '1'),
                //   ('Số ngày nghỉ không lương', '0'),
                //   ('Số ngày nghỉ không lương', '160/192'),
                //   ('Tổng công hưởng lương', '24'),
                // ], highlightLast: true),
                // const SizedBox(height: 16),
              ]),
              const SizedBox(height: 8),
              // _buildCollapseTitle('Thông tin thu nhập thực tế', [
              //   const Padding(
              //     padding: EdgeInsets.only(bottom: 8.0),
              //     child: Divider(color: AppColors.border),
              //   ),
              //   Text('Các khoản khấu trừ',
              //       style: TextStyles.caption
              //           .copyWith(fontWeight: FontWeight.bold)),
              //   const SizedBox(height: 8),
              //   _buildInfoSection([
              //     ('Trích nộp bảo hiểm bắt buộc', '15.656.292'),
              //     ('Phí công đoàn', '6.709.840'),
              //   ]),
              //   const Padding(
              //     padding: EdgeInsets.symmetric(vertical: 8.0),
              //     child: Divider(color: AppColors.border),
              //   ),
              //   Text('Chế độ đãi ngộ',
              //       style: TextStyles.caption
              //           .copyWith(fontWeight: FontWeight.bold)),
              //   const SizedBox(height: 8),
              //   _buildInfoSection([
              //     ('Lorem ipsum dolor sit amet', '23'),
              //     ('Lorem ipsum dolor sit amet', '1'),
              //     ('Lorem ipsum dolor sit amet', '0'),
              //   ]),
              //   const Padding(
              //     padding: EdgeInsets.symmetric(vertical: 8.0),
              //     child: Divider(color: AppColors.border),
              //   ),
              //   Text('Thuế thu nhập cá nhân',
              //       style: TextStyles.caption
              //           .copyWith(fontWeight: FontWeight.bold)),
              //   const SizedBox(height: 8),
              //   _buildInfoSection([
              //     ('Lorem ipsum dolor sit amet', '23'),
              //     ('Lorem ipsum dolor sit amet', '1'),
              //   ]),
              //   const Padding(
              //     padding: EdgeInsets.symmetric(vertical: 8.0),
              //     child: Divider(color: AppColors.border),
              //   ),
              //   Text('Thực lĩnh',
              //       style: TextStyles.caption
              //           .copyWith(fontWeight: FontWeight.bold)),
              //   const SizedBox(height: 8),
              //   _buildInfoSection([
              //     ('Lorem ipsum dolor sit amet', '23'),
              //     ('Lorem ipsum dolor sit amet', '1'),
              //   ]),
              //   const SizedBox(height: 24),
              // ]),
            ],
          ),
        ),
      ),
    );
  }
}
