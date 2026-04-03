import 'dart:ui';

abstract class AppColors {
  static const Color primary = Color(0xFF8D2929);
  static const Color secondary = Color(0xFF580422);
  static const Color accent = Color(0xFF8D5454);
  static const Color darkBackground = Color(0xFF580422);
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF4F6F8);
  static const Color grayText = Color(0xFF7F7776);
  static const Color darkText = Color(0xFF101732);
  static const Color lightText = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFF4F4F5);
  static const Color border = Color(0xFFEBEBEB);
  static const Color greenCheck = Color(0xFF2E9D00);
  static const Color warning = Color(0xFFF89A04);
  static const Color redError = Color(0xFFF04438);
  static const Color gray = Color(0xFF8F8F8F);

  static const List<Color> defaultGradient = [
    primary,
    accent,
  ];
}
