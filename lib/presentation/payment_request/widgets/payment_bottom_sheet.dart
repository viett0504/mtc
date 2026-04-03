import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PaymentBottomSheet extends StatelessWidget {
  final Function(String) onSelected;
  final List<String> options;
  final String selectedOptions;

  const PaymentBottomSheet(
      {super.key,
      required this.onSelected,
      required this.options,
      required this.selectedOptions});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Container(
      child: ListView.separated(
          itemBuilder: (context, index) {
            final option = options[index];
            final isSelected = option == selectedOptions;
            return ListTile(
              title: Text(
                option,
                style: TextStyles.caption2.copyWith(
                    color: isSelected ? Color(0xFF8D2929) : Colors.black,fontWeight: isSelected?FontWeight.w500:FontWeight.w400),
              ),
              onTap: () {
                onSelected(option);
              },
            );
          },
          shrinkWrap: true,
          separatorBuilder: (_, __) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(
                  height: 1,
              thickness: 1,
              color: Colors.grey[300],
                ),
          ),
          itemCount: options.length),
    ));
  }
}
