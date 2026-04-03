import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

class StatusManagerDialog extends StatelessWidget {
  final OTManagerStatus initStatus;
  final Function(OTManagerStatus) onTap;

  const StatusManagerDialog({
    super.key,
    required this.initStatus,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          child: const Text(
            'Trạng thái',
            style: TextStyles.caption,
          ),
        ),
        const Divider(color: AppColors.border),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: OTManagerStatus.values
                .mapIndexed(
                  (index, status) => InkWell(
                    onTap: () {
                      onTap(status);
                      Get.back();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          status.title,
                          style: TextStyles.caption.copyWith(
                            color: status == initStatus
                                ? AppColors.primary
                                : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (index < OTManagerStatus.values.length - 1)
                          const Divider(color: AppColors.border),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(
          width: double.infinity,
          height: 32,
        ),
      ],
    );
  }
}
