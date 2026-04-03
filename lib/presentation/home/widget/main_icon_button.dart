import 'package:base_getx/presentation/home/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/marquee_widget.dart';

class MainIconButton extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String subtitle;
  final String? iconPath;
  final VoidCallback onTap;
  final HomeController controller;
  final bool isCheck;

  const MainIconButton({
    super.key,
    this.icon,
    required this.title,
    required this.subtitle,
    this.iconPath,
    required this.onTap,
    required this.controller,
    this.isCheck = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              child: IconButton(
                onPressed: onTap,
                padding: EdgeInsets.zero,
                icon: iconPath != null
                    ? isCheck
                        ? Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Image.asset(
                              iconPath!,
                              width: 24,
                              height: 24,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: SvgPicture.asset(
                              iconPath!,
                              width: 24,
                              height: 24,
                              fit: BoxFit.fill,
                              alignment: Alignment.center,
                            ),
                          )
                    : Icon(icon, size: 24, color: AppColors.primary),
                style: IconButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Text với chiều cao cố định
            SizedBox(
              height: 18,
              child: MarqueeWidget(
                child: Text(
                  title,
                  style: TextStyles.title2,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            SizedBox(
              height: 18,
              child: MarqueeWidget(
                child: Text(
                  subtitle,
                  style: TextStyles.title2,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
