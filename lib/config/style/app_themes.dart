import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract class AppThemes {
  static ThemeData get light {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.lightBackground,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: ZoomPageTransitionsBuilder(
            allowEnterRouteSnapshotting: false,
          ),
        },
      ),
      appBarTheme: const AppBarTheme(
        color: AppColors.primary,
        titleTextStyle: TextStyles.heading1,
        iconTheme: IconThemeData(
          color: AppColors.lightText,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyles.heading2,
        bodyLarge: TextStyles.bodyText,
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: AppColors.accent, // Accent color for buttons
        textTheme: ButtonTextTheme.primary,
      ),
      colorScheme: ColorScheme.fromSwatch().copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        background: AppColors.darkBackground,
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.darkBackground, // Dark background
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: ZoomPageTransitionsBuilder(
            allowEnterRouteSnapshotting: false,
          ),
        },
      ),
      appBarTheme: const AppBarTheme(
        color: AppColors.darkBackground, // Dark background for AppBar
        titleTextStyle: TextStyles.heading1,
        iconTheme: IconThemeData(
          color: AppColors.lightText,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyles.heading2,
        bodyLarge: TextStyles.bodyText,
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: AppColors.accent,
        textTheme: ButtonTextTheme.primary,
      ),
      colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        background: AppColors.darkBackground,
      ),
    );
  }
}