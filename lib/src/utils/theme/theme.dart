
import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/theme/widget_theme/app_bar_theme.dart';
import 'package:sbbu_e_attendance/src/utils/theme/widget_theme/bottom_sheet_theme.dart';
import 'package:sbbu_e_attendance/src/utils/theme/widget_theme/check_box_theme.dart';
import 'package:sbbu_e_attendance/src/utils/theme/widget_theme/chip_theme.dart';
import 'package:sbbu_e_attendance/src/utils/theme/widget_theme/elevated_button_theme.dart';
import 'package:sbbu_e_attendance/src/utils/theme/widget_theme/outline_button_theme.dart';
import 'widget_theme/text_theme.dart';

class UAppTheme {
  // private constructor
  UAppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    disabledColor: AppColors.grey,
    textTheme: UTextTheme.lightTextTheme,
    chipTheme: UChipTheme.lightChipTheme,
    scaffoldBackgroundColor: AppColors.lightBackground,
    appBarTheme: UAppBarTheme.lightAppBarTheme,
    checkboxTheme: UCheckboxTheme.lightCheckboxTheme,
    bottomSheetTheme: UBottomSheetTheme.lightBottomSheetTheme,
    elevatedButtonTheme: UElevatedButtonTheme.lightElevatedButtonTheme,
    outlinedButtonTheme: UOutlinedButtonTheme.lightOutlinedButtonTheme,
    //inputDecorationTheme: UTextFormFieldTheme.lightInputDecorationTheme,
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    brightness: Brightness.dark,
    primaryColor: AppColors.primary,
    disabledColor: AppColors.grey,
    textTheme: UTextTheme.darkTextTheme,
    chipTheme: UChipTheme.darkChipTheme,
    scaffoldBackgroundColor: AppColors.darkBackground,
    appBarTheme: UAppBarTheme.darkAppBarTheme,
    checkboxTheme: UCheckboxTheme.darkCheckboxTheme,
    bottomSheetTheme: UBottomSheetTheme.darkBottomSheetTheme,
    elevatedButtonTheme: UElevatedButtonTheme.darkElevatedButtonTheme,
    outlinedButtonTheme: UOutlinedButtonTheme.darkOutlinedButtonTheme,
    //inputDecorationTheme: UTextFormFieldTheme.darkInputDecorationTheme,
  );
}
