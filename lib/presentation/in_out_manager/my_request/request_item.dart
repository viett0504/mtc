import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/image_preview_screen.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RequestItem extends StatelessWidget {
  final MyInOutRequest request;
  final Function(String) onRefused;
  final Function() onApproved;
  final bool? isMyRequest;

  const RequestItem({
    super.key,
    required this.request,
    required this.onRefused,
    required this.onApproved,
    this.isMyRequest,
  });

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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        request.stateList.title,
        style: TextStyles.title2.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildContent(
    String title,
    String contentLeft,
    String contentRight, {
    String? subContentLeft,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: Fonts.lexend,
                fontSize: 13,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(contentLeft, style: TextStyles.caption),
                ),
                const Spacer(),
                Expanded(
                  flex: 5,
                  child: Text(contentRight, style: TextStyles.caption),
                ),
              ],
            ),
            if (subContentLeft != null && subContentLeft.isNotEmpty == true)
              Text(subContentLeft, style: TextStyles.caption),
          ],
        ),
      );

  // Widget mới: Hiển thị giờ sửa với icon và màu sắc tinh tế
  Widget _buildEditedTimeSection() {
    final isCheckIn = request.type == 'check_in';
    final iconData = isCheckIn ? Icons.login_rounded : Icons.logout_rounded;
    final iconColor = isCheckIn ? const Color(0xFF4CAF50) : const Color(0xFFFF9800);
    final label = isCheckIn ? 'Giờ vào' : 'Giờ ra';
    final borderColor =
        isCheckIn ? const Color(0xFF4CAF50).withValues(alpha: 0.3) : const Color(0xFFFF9800).withOpacity(0.3);

    return Container(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: borderColor,
            width: 3,
          ),
        ),
      ),
      padding: const EdgeInsets.only(left: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Giờ sửa',
            style: TextStyle(
              fontFamily: Fonts.lexend,
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  iconData,
                  size: 18,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      request.time.fullHour(),
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context) {
    List<ImageUrl> images = request.attachmentUrl;

    if (images.isEmpty) return const SizedBox();

    final displayCount = images.length > 3 ? 3 : images.length;
    final remainingCount = images.length > 3 ? images.length - 3 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Row(
            children: [
              const Icon(
                Icons.image_outlined,
                size: 16,
                color: Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                'Ảnh đính kèm',
                style: TextStyles.bodyText.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${images.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 100,
          child: Row(
            children: List.generate(displayCount, (index) {
              final imageData = images[index];
              final isLastImage = index == 2 && remainingCount > 0;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < displayCount - 1 ? 8 : 0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        imageData != null
                            ? Image.network(
                                '${AppConstants.baseUrl}${imageData.url?.replaceFirst(RegExp(r'^/'), '')}',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _buildErrorImage(),
                              )
                            : _buildErrorImage(),
                        if (isLastImage)
                          Container(
                            color: Colors.black.withValues(alpha: 0.7),
                          ),
                        if (isLastImage)
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '+$remainingCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'ảnh khác',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              _showImageDialog(context, images, index);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorImage() {
    return Container(
      color: AppColors.border.withValues(alpha: 0.3),
      child: const Icon(
        Icons.image_not_supported,
        color: Colors.grey,
      ),
    );
  }

  void _showImageDialog(BuildContext context, List<ImageUrl> images, int initialIndex) {
    ImagePreviewDialog.show(
      context,
      currentIndex: initialIndex,
      imageUrls: images,
    );
  }

  Widget _buildAction() => Builder(
        builder: (context) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(color: AppColors.border, height: 1),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(50, 44),
                          side: BorderSide(
                            color: (isMyRequest ?? true) ? Colors.red.shade400 : Colors.grey.shade400,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          if (isMyRequest ?? true) {
                            onRefused('');
                          } else {
                            CustomDialog.showInputDialog(
                              context,
                              title: 'Lý do từ chối',
                              hint: 'Nhập lý do từ chối',
                              canEmpty: false,
                              negativeAction: () => Get.back(),
                              positiveAction: (reason) {
                                onRefused(reason);
                              },
                            );
                          }
                        },
                        child: Text(
                          (isMyRequest ?? true) ? 'Hủy phiếu' : 'Từ chối',
                          style: TextStyles.caption.copyWith(
                            color: (isMyRequest ?? true) ? Colors.red.shade700 : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (isMyRequest == false) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(50, 44),
                            backgroundColor: AppColors.primary.withValues(alpha: 0.9),
                            elevation: 2,
                            shadowColor: AppColors.primary.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: onApproved,
                          child: Text(
                            "Duyệt",
                            style: TextStyles.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  request.date.fullDayNameTimeFormat(),
                  style: TextStyles.bodyText.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildStateList(),
            ],
          ),
          const Divider(color: AppColors.border, height: 24),
          _buildContent(
            'Nhân viên yêu cầu',
            request.employeeId.name,
            request.employeeId.jobTitle,
            subContentLeft: request.employeeId.code,
          ),
          const Divider(color: AppColors.border, height: 24),
          _buildContent(
            'Giờ kế hoạch',
            'Giờ vào: ${request.validCheckin.fullHour()}',
            'Giờ ra: ${request.validCheckout.fullHour()}',
          ),
          const Divider(color: AppColors.border, height: 24),
          _buildContent(
            'Giờ thực tế',
            'Giờ vào: ${request.actualCheckIn.fullHour()}',
            'Giờ ra: ${request.actualCheckOut.fullHour()}',
          ),
          const Divider(color: AppColors.border, height: 24),
          _buildEditedTimeSection(), // Widget mới
          const Divider(color: AppColors.border, height: 24),
          _buildContent('Lý do sửa', request.reason, ''),
          const Divider(color: AppColors.border, height: 24),
          _buildImageGrid(context),
          (request.state == StateList.approved.state ||
                  request.state == StateList.refused.state ||
                  request.state == StateList.cancel.state)
              ? const SizedBox()
              : _buildAction(),
          //   _buildAction(),
        ],
      ),
    );
  }
}
