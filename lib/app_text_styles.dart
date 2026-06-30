import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Ganti 'Poppins' dengan font lain jika belum setup
  static const String _font = 'Poppins';

  static const TextStyle heading1 = TextStyle(
    fontFamily: _font,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static const TextStyle heading2 = TextStyle(
    fontFamily: _font,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static const TextStyle heading3 = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textDark,
  );

  static const TextStyle bodyGrey = TextStyle(
    fontFamily: _font,
    fontSize: 13,
    color: AppColors.textGrey,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    color: AppColors.textGrey,
  );

  static const TextStyle buttonText = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );
}
