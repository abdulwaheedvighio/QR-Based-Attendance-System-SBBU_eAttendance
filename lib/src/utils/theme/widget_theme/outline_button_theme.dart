import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class UOutlinedButtonTheme {
  UOutlinedButtonTheme._();

  /// 🌞 Light Theme
  static final lightOutlinedButtonTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      elevation: 0,
      foregroundColor: AppColors.lightTextPrimary, // text color
      side: const BorderSide(color: AppColors.primary), // border
      textStyle: const TextStyle(
        fontSize: 16,
        color: AppColors.lightTextPrimary,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(
        vertical: USizes.buttonHeightMd,
        horizontal: 20,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(USizes.buttonRadius),
      ),
    ),
  );

  /// 🌚 Dark Theme
  static final darkOutlinedButtonTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.darkTextPrimary, // text color
      side: const BorderSide(color: AppColors.secondaryLight), // border (slightly lighter for contrast)
      textStyle: const TextStyle(
        fontSize: 16,
        color: AppColors.darkTextPrimary,
        fontWeight: FontWeight.w600,
      ),
      padding: EdgeInsets.symmetric(
        vertical: USizes.buttonHeightMd,
        horizontal: 20,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(USizes.buttonRadius),
      ),
    ),
  );
}
