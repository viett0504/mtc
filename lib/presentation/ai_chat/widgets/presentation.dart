import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:go_router/go_router.dart';

class AIChatPresentPage extends StatelessWidget {
  const AIChatPresentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
              style: IconButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                backgroundColor: Colors.white,
                elevation: 1, // Nổi lên
                shadowColor: Colors.black54,
              ),
              onPressed: () => Get.back(),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: Colors.black,
              ))),
      body: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: size.width * 0.35,
                  padding: const EdgeInsets.symmetric(vertical: 50),
                  child: Image.asset(Assets.images.logo2.path),
                ),
                Text('Chào mừng bạn',
                    style: TextStyles.heading1
                        .copyWith(fontSize: 26, color: AppColors.primary)),
                const SizedBox(height: 8),
                Text('đến với AIThinhCuong',
                    style: TextStyles.heading1
                        .copyWith(fontSize: 26, color: AppColors.primary)),
                const SizedBox(height: 32),
                Text(
                  'Hãy bắt đầu chat với tôi.',
                  style: TextStyles.bodyText
                      .copyWith(fontSize: 16, color: const Color(0xFF616161)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bạn có thể hỏi tôi bất cứ điều gì.',
                  style: TextStyles.bodyText
                      .copyWith(fontSize: 16, color: const Color(0xFF616161)),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              child: FilledButton(
                  style: FilledButton.styleFrom(
                    fixedSize: Size(size.width, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    await PreferenceSource.call.putFirstUseAI(false);
                    Get.toNamed(Routes.aiChat);
                  },
                  child: const Text('Bắt đầu')),
            ),
          )
        ],
      ),
    );
  }
}
