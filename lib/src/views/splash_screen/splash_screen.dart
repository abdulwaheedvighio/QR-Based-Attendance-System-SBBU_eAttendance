import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/app_images.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/onboarding_screen/onboarding_screen.dart';


class SplashScreen extends StatefulWidget {
  static const routeName = "/SplashScreen";
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    /// Fade + Scale for Logo
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _scaleAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.elasticOut);

    /// Slide for Text
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1), // Slide from bottom
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    /// Start Animations
    _fadeController.forward().whenComplete(() => _slideController.forward());

    /// Navigate after 4 sec
    Timer(const Duration(seconds: 4), () {
      // Get.to(() => OnboardingScreen());
      Navigator.pushReplacementNamed(context, OnboardingScreen.routeName);
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primary], // 🔥 Gradient
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// --- Logo Fade + Scale ---
              FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Image.asset(AppImages.appLogo, height: 130),
                ),
              ),


              const SizedBox(height: 25),

              /// --- Title + Tagline Slide Up ---
              SlideTransition(
                position: _slideAnimation,
                child: Column(
                  children: [
                    Text(
                      "SBBU SBA",
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: AppColors.lightSurface,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "QR Based Attendance System",
                      style:
                      Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.lightSurface.withOpacity(0.8),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Smart | Secure | Fast",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.lightSurface.withOpacity(0.7),
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
