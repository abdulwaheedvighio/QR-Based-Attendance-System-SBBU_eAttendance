import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/constants/sizes.dart';


class SocialButtons extends StatelessWidget {
  const SocialButtons({
    super.key, required this.logo, required this.onTab,
  });

  final String logo;
  final VoidCallback onTab;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(100),
      ),
      child: IconButton(
        onPressed: onTab,
        icon: Image.asset(
          logo,
          width: USizes.iconMd,
          height: USizes.iconMd,
        ),
      ),
    );
  }
}
