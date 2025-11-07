import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class UChipTheme {
  // Private constructor
  UChipTheme._();

  /// 🌞 Light Theme
  static ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: AppColors.disabled.withOpacity(0.4),
    labelStyle: const TextStyle(
      color: AppColors.lightTextPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    selectedColor: AppColors.primary,
    backgroundColor: AppColors.lightSurface,
    secondarySelectedColor: AppColors.secondaryLight.withOpacity(0.8),
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
    checkmarkColor: AppColors.lightSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.primary),
    ),
  );

  /// 🌚 Dark Theme
  static ChipThemeData darkChipTheme = ChipThemeData(
    disabledColor: AppColors.disabled,
    labelStyle: const TextStyle(
      color: AppColors.darkTextPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    selectedColor: AppColors.primary,
    backgroundColor: AppColors.darkSurface,
    secondarySelectedColor: AppColors.secondary.withOpacity(0.8),
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
    checkmarkColor: AppColors.darkSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.primary),
    ),
  );
}
