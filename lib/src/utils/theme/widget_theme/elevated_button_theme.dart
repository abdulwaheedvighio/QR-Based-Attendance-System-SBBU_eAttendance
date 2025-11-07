import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class UElevatedButtonTheme {
  UElevatedButtonTheme._();

  /// 🌞 Light Theme
  static final lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      foregroundColor: AppColors.lightSurface, // text & icon color
      backgroundColor: AppColors.primary, // button bg
      disabledForegroundColor: AppColors.lightTextSecondary, // disabled text
      disabledBackgroundColor: AppColors.disabled, // disabled bg
      side: const BorderSide(color: AppColors.primaryDark), // border
      padding: const EdgeInsets.symmetric(vertical: USizes.buttonHeightMd),
      textStyle: const TextStyle(
        fontSize: 16,
        color: AppColors.lightSurface,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(USizes.buttonRadius)),
      ),
    ),
  );

  /// 🌚 Dark Theme
  static final darkElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      foregroundColor: AppColors.darkSurface,
      backgroundColor: AppColors.primary,
      disabledForegroundColor: AppColors.darkTextSecondary,
      disabledBackgroundColor: AppColors.disabled,
      side: const BorderSide(color: AppColors.primary),
      padding: EdgeInsets.symmetric(vertical: USizes.buttonHeightSm),
      textStyle: const TextStyle(
        fontSize: 16,
        color: AppColors.darkTextPrimary,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(USizes.buttonRadius)),
      ),
    ),
  );
}
