import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavigateBottomsheet extends StatelessWidget {
  final String firstOption;
  final Function() onTapFirstOption;
  final String sencondOption;
  final Function() onTapSecondOption;
  final String? threeOption;
  final Function()? onTapthreeOptionOption;

  const NavigateBottomsheet({
    super.key,
    required this.firstOption,
    required this.onTapFirstOption,
    required this.sencondOption,
    required this.onTapSecondOption,
    this.threeOption,
    this.onTapthreeOptionOption,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  Get.back();
                  onTapFirstOption();
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      firstOption,
                      style: TextStyles.caption.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(color: AppColors.border),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  Get.back();
                  onTapSecondOption();
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      sencondOption,
                      style: TextStyles.caption.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    threeOption != null ? const Divider(color: AppColors.border) : const SizedBox(),
                  ],
                ),
              ),
              threeOption != null
                  ? InkWell(
                      onTap: () {
                        Get.back();
                        onTapthreeOptionOption!();
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            threeOption ?? '',
                            style: TextStyles.caption.copyWith(
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(),
            ],
          ),
        ),
        const SizedBox(
          width: double.infinity,
          height: 40,
        ),
      ],
    );
  }
}
