import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class UAppBarTheme {
  UAppBarTheme._();

  // Light Theme AppBar
  static const lightAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: AppColors.lightSurface,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(
      color: AppColors.lightTextPrimary,
      size: USizes.iconMd,
    ),
    actionsIconTheme: IconThemeData(
      color: AppColors.lightTextPrimary,
      size: USizes.iconMd,
    ),
    titleTextStyle: TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: AppColors.lightTextPrimary,
    ),
  );

  // Dark Theme AppBar
  static const darkAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: AppColors.darkSurface,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(
      color: AppColors.darkTextPrimary,
      size: USizes.iconMd,
    ),
    actionsIconTheme: IconThemeData(
      color: AppColors.darkTextPrimary,
      size: USizes.iconMd,
    ),
    titleTextStyle: TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: AppColors.darkTextPrimary,
    ),
  );
}
