import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/constants/sizes.dart';
import 'package:sbbu_e_attendance/src/utils/helper/helper_function.dart';
import 'package:sbbu_e_attendance/src/views/auth_screens/login_screen/widget/login_form_widget.dart';
import 'package:sbbu_e_attendance/src/views/auth_screens/login_screen/widget/login_ui_header.dart';


class LoginScreen extends StatefulWidget {
  static const routeName = "/LoginScreen";
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {

    final isDark = HelperFunction.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Padding(
        padding: const EdgeInsets.all(USizes.defaultSpace),
        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoginUIHeader(),
            SizedBox(height: USizes.spaceBtwSections,),
            LoginFormWidget(),
          ],
        ),
      ),
    );
  }
}
