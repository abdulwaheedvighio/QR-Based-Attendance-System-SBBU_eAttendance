import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class UCheckboxTheme {
  UCheckboxTheme._();

  // ✅ Light Theme Checkbox
  static CheckboxThemeData lightCheckboxTheme = CheckboxThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(USizes.xs),
    ),
    checkColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.lightSurface; // white check when selected
      }
      return AppColors.lightTextPrimary; // black check when not selected
    }),
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary; // brand primary when selected
      }
      return Colors.transparent; // no fill when not selected
    }),
    overlayColor: WidgetStateProperty.all(AppColors.secondary.withOpacity(0.1)),
  );

  // 🌙 Dark Theme Checkbox
  static CheckboxThemeData darkCheckboxTheme = CheckboxThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(USizes.xs),
    ),
    checkColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.darkSurface; // dark background check
      }
      return AppColors.darkTextPrimary; // white check when not selected
    }),
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary; // brand primary in dark mode too
      }
      return Colors.transparent;
    }),
    overlayColor: WidgetStateProperty.all(AppColors.secondaryLight.withOpacity(0.2)),
  );
}

