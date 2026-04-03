import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/marquee_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Khai báo các giá trị const chung
const _kIconSize = 24.0;
const _kIconContainerRadius = 12.0;
const _kIconPadding = 9.0;
const _kItemHeight = 90.0;
const _kTitleHeight = 20.0;

class QuickActionButtonWidget extends StatelessWidget {
  final String iconsPath;
  final String? title;
  final VoidCallback? onTap; // Sử dụng VoidCallback thay cho Function()

  const QuickActionButtonWidget({
    super.key,
    required this.iconsPath,
    this.title,
    this.onTap,
  });

  // Tách riêng Widget Icon Container để gọn code trong Build
  Widget _buildIconContainer() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(_kIconContainerRadius)),
        boxShadow: [
          BoxShadow(
            color: Color(0x19000000), // Colors.black.withOpacity(0.1)
            spreadRadius: 0,
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(_kIconPadding),
      child: SvgPicture.asset(
        iconsPath,
        height: _kIconSize,
        width: _kIconSize,
      ),
    );
  }

  // Tách riêng Widget Title để gọn code trong Build
  Widget _buildTitle() {
    return SizedBox(
      height: _kTitleHeight,
      child: MarqueeWidget(
        child: Text(
          title ?? '',
          style: TextStyles.bodyText.copyWith(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: _kItemHeight,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0), // Thêm padding ngang nhẹ
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildIconContainer(),
                const SizedBox(height: 6),
                _buildTitle(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
