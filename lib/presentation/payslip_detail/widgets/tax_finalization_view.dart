import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

class TaxFinalizationView extends StatelessWidget {
  const TaxFinalizationView({super.key});

  Widget _buildInfoSection(
    List<(String, String)> infos, {
    bool highlightLast = false,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
                          color: highlight ? AppColors.primary : Colors.black,
                        ),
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
                if (index < infos.length - 1) const Divider(color: AppColors.border),
              ],
            );
          }).toList(),
        ),
      );

  Widget _buildCollapseTitle(
    String title,
    List<Widget> children, {
    bool initExpand = false,
  }) =>
      ExpansionTile(
        title: Text(
          title,
          style: TextStyles.caption,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedBackgroundColor: Colors.white,
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        collapsedIconColor: Colors.black,
        initiallyExpanded: initExpand,
        iconColor: Colors.black,
        childrenPadding: const EdgeInsets.only(left: 8, right: 8),
        children: children,
      );

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Text(
            'Không có dữ liệu',
          ),
        ),

        // Column(
        //   children: [
        //     _buildInfoSection([
        //       ('Bảo hiểm được trừ', '17.743.730'),
        //       ('Số thuế TNCN đã khấu trừ', '12.987.000'),
        //     ]),
        //     const SizedBox(height: 8),
        //     _buildCollapseTitle('Thông tin quyết toán thuế TNCN', initExpand: true, [
        //       const Padding(
        //         padding: EdgeInsets.only(bottom: 8.0),
        //         child: Divider(color: AppColors.border),
        //       ),
        //       Text('Thông tin chi tiết',
        //           style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
        //       const SizedBox(height: 8),
        //       _buildInfoSection([
        //         ('Công ty nhận uỷ quyền QTT', 'Thịnh Cường'),
        //         ('Tổng thu nhập chịu thuế', '227.000.000'),
        //         ('Số lượng NPT', '227.000.000'),
        //         ('Tổng số tiền giảm trừ gia cảnh', '227.000.000'),
        //         ('Tổng bảo hiểm được trừ', '227.000.000'),
        //         ('Tổng thuế TNCN đã khấu trừ', '227.000.000'),
        //         ('Tổng số thuế phải nộp', '227.000.000'),
        //         ('Số thuế đã nộp thừa ( số thuế được hoàn)', '227.000.000'),
        //         ('Số thuế phải bổ sung', '227.000.000'),
        //       ]),
        //       const SizedBox(height: 8),
        //       Text('Diễn giải (nếu có)',
        //           style: TextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
        //       const SizedBox(height: 8),
        //       Container(
        //         constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 20),
        //         decoration: BoxDecoration(
        //             color: Colors.white,
        //             borderRadius: BorderRadius.circular(16),
        //             border: Border.all(color: AppColors.border)),
        //         padding: const EdgeInsets.all(10),
        //         child: Text('Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus at felis metus. Suspendisse ultrices dignissim arcu, in aliquet augue iaculis in. Sed lobortis enim at est tempor dignissim. Mauris fringilla dictum finibus.', style: TextStyles.bodyText.copyWith(
        //             fontSize: 14)),
        //       ),
        //       const SizedBox(height: 16),
        //     ]),
        //     const SizedBox(height: 8),
        //     _buildCollapseTitle('Thông tin người phụ thuộc giảm trừ gia cảnh', [])
        //   ],
        // ),
      ),
    );
  }
}
