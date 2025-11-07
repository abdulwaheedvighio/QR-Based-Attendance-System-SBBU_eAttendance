import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_elevated_button_widget.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_images.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_text.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/constants/sizes.dart';
import 'package:sbbu_e_attendance/src/utils/helper/device_helper.dart';
import 'package:sbbu_e_attendance/src/views/auth_screens/login_screen/login_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  static const routeName = "/OnboardingScreen";
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int currentIndex = 0;

  void nextPage() {
    if (currentIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      goToLogin();
    }
  }

  void skipPage() {
    goToLogin();
  }

  void goToLogin() {
    Navigator.pushNamed(context, LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // PageView for Onboarding Pages
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            children: [
              onboardingPage(
                imagePath: AppImages.onboardingImage1,
                title: UTexts.onBoardingTitle1,
                subTitle: UTexts.onBoardingSubTitle1,
                textStyle: textStyle,
              ),
              onboardingPage(
                imagePath: AppImages.onboardingImage2,
                title: UTexts.onBoardingTitle2,
                subTitle: UTexts.onBoardingSubTitle2,
                textStyle: textStyle,
              ),
              onboardingPage(
                imagePath: AppImages.onboardingImage3,
                title: UTexts.onBoardingTitle3,
                subTitle: UTexts.onBoardingSubTitle3,
                textStyle: textStyle,
              ),
            ],
          ),

          // Dot Indicator
          Positioned(
            bottom: UDeviceHelper.getBottomNavigationBarHeight() * 2,
            child: SmoothPageIndicator(
              controller: _pageController,
              count: 3,
              effect: ExpandingDotsEffect(
                dotHeight: 7,
                dotWidth: 13,
                activeDotColor: AppColors.primary,
              ),
              onDotClicked: (index) {
                _pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
            ),
          ),

          // Skip Button
          if (currentIndex < 2)
            Positioned(
              top: UDeviceHelper.getAppBarHeight(),
              right: 0,
              child: TextButton(
                onPressed: skipPage,
                child: Text(
                  "Skip",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          // Next / Get Started Button
          Positioned(
            bottom: USizes.spaceBtwItems,
            left: USizes.defaultSpace,
            right: USizes.defaultSpace,
            child: CustomElevatedButtonWidget(
              text: currentIndex == 2 ? "Get Started" : "Next",
              borderRadius: 2.0,
              onPressed: nextPage,
            ),
          ),
        ],
      ),
    );
  }

  // Reusable Onboarding Page Widget
  Widget onboardingPage({
    required String imagePath,
    required String title,
    required String subTitle,
    required TextTheme textStyle,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        left: USizes.defaultSpace,
        right: USizes.defaultSpace,
        top: UDeviceHelper.getAppBarHeight(),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Image.asset(
            imagePath,
            width: 250,
          ),
          const SizedBox(height: USizes.spaceBtwSections),
          Text(
            title,
            style: textStyle.headlineSmall,
          ),
          const SizedBox(height: USizes.spaceBtwSections),
          Text(
            subTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 180),
        ],
      ),
    );
  }
}
