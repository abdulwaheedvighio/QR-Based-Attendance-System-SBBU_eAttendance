
import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_text.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';


class LoginDividerFormWidget extends StatelessWidget {
  const LoginDividerFormWidget({
    super.key,
    required this.isDark,
    required this.textTheme,
  });

  final bool isDark;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(
            indent: 60,
            endIndent: 5,
            thickness: 0.5,
            color: isDark ? AppColors.lightBackground : AppColors.darkBackground,
          ),
        ),
        Text(UTexts.orSignInWith, style: textTheme.labelMedium),
        Expanded(
          child: Divider(
            indent: 5,
            endIndent: 60,
            thickness: 0.5,
            color: isDark ? AppColors.lightBackground : AppColors.darkBackground,
          ),
        ),
      ],
    );
  }
}
