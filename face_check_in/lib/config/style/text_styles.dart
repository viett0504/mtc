import 'package:flutter/material.dart';

class Fonts {
  static const String lexend = "Lexenc";
}

class TextStyles {
  static const TextStyle heading1 = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );

  // Tiêu đề vừa
  static const TextStyle heading2 = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle title = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle text14 = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle title2 = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  // Nội dung văn bản
  static const TextStyle bodyText = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 14,
    fontWeight: FontWeight.w300,
  );

  // Ghi chú hoặc caption
  static const TextStyle caption = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle caption2 = TextStyle(
    fontFamily: Fonts.lexend,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );
}