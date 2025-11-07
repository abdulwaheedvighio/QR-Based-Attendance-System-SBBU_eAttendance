import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_elevated_button_widget.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_form_field_widget.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_text.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/constants/sizes.dart';

class LoginFormWidget extends StatefulWidget {
  const LoginFormWidget({super.key});

  @override
  State<LoginFormWidget> createState() => _LoginFormWidgetState();
}

class _LoginFormWidgetState extends State<LoginFormWidget> {
  bool rememberMe = false;
  bool obscureText = false;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    /// ✅ Access AuthService Provider
    final authService = Provider.of<AuthService>(context);

    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Email
          CustomTextFormFieldWidget(
            controller: emailController,
            hintText: "Email",
            prefixIcon: CupertinoIcons.mail,
          ),
          const SizedBox(height: 20),

          /// Password
          CustomTextFormFieldWidget(
            controller: passwordController,
            obscureText: obscureText,
            hintText: "Password",
            prefixIcon: CupertinoIcons.lock,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  obscureText = !obscureText;
                });
              },
              icon: Icon(
                obscureText
                    ? CupertinoIcons.eye_slash
                    : CupertinoIcons.eye,
              ),
            ),
          ),

          /// Remember Me + Forgot Password
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: rememberMe,
                    onChanged: (value) {
                      setState(() {
                        rememberMe = value ?? false;
                      });
                    },
                  ),
                  Text(
                    UTexts.rememberMe,
                    style: textStyle.bodyMedium,
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  // TODO: Forgot Password Navigation
                },
                child: Text(
                  UTexts.forgetPassword,
                  style: textStyle.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: USizes.spaceBtwItems),

          /// ✅ Login Button (Integrated with AuthService)
          CustomElevatedButtonWidget(
            text: authService.isLoading ? "Logging in..." : "Login",
            isLoading: authService.isLoading,
            borderRadius: 12.0,
            onPressed: authService.isLoading
                ? null
                : () {
              final email = emailController.text.trim();
              final password = passwordController.text.trim();

              if (email.isEmpty || password.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please enter both email and password."),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                return;
              }

              authService.userLogin(context, email, password);
            },
          ),

          SizedBox(height: USizes.spaceBtwItems),

          /// Sign Up Link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomTextWidget(
                text: "Don't have an account?",
                fontSize: 14,
                color:
                isDark ? AppColors.darkTextPrimary : AppColors.lightText,
              ),
              TextButton(
                onPressed: () {
                  // TODO: Navigate to SignUp Screen
                },
                child: CustomTextWidget(
                  text: "Sign Up",
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
