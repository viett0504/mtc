import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/widget_extensions.dart';

class CommonTableSimple extends StatelessWidget {
  final String? title;
  final List<Map<String, String>> data;

  const CommonTableSimple({
    super.key,
    this.title,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 16, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title != null
          ? Container(
            width: MediaQuery.sizeOf(context).width * 0.6,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border.symmetric(vertical: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Text(
              title!,
              style: TextStyles.bodyText.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          )
          : const SizedBox.shrink(),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(title == null ? 16 : 0),
                topRight: const Radius.circular(16),
                bottomLeft: const Radius.circular(16),
                bottomRight: const Radius.circular(16),
              ),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: ListView.separated(
              itemCount: data.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (_, __) => const Divider(
                color: Color(0xffE7E7E8),
                height: 0,
              ).paddingSymmetric(vertical: 3),
              itemBuilder: (context, index) {
                final item = data[index];
                final isLast = index == data.length - 1;
                return Padding(
                  padding: isLast ? EdgeInsets.only(top: 12, bottom: 0) : EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['key'] ?? '',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['value'] ?? '--',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
