import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_images.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_text.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/constants/sizes.dart';


class LoginUIHeader extends StatelessWidget {
  const LoginUIHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        Image.asset(
          AppImages.appLogo,
          width: size.width * 0.25,
          height: size.width * 0.25,
        ),

        CustomTextWidget(
          text: UTexts.loginTitle,
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        ),
        const SizedBox(height: USizes.spaceBtwInputFields),
        CustomTextWidget(
          text: UTexts.loginSubTitle,
          fontSize: 16,
          color: isDark
              ? AppColors.darkTextPrimary.withValues(alpha: 0.7)
              : AppColors.lightTextPrimary.withValues(alpha: 0.7),
        ),
      ],
    );
  }
}
