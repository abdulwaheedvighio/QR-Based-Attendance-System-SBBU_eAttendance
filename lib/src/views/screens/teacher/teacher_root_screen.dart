import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_teacher/TeacherListSection.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_dashboard_screen/teacher_dashboard_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_profile_screen/teacher_profile_screen.dart';


class TeacherRootScreen extends StatefulWidget {
  static const routeName = "/TeacherRootScreen";

  const TeacherRootScreen({super.key});

  @override
  State<TeacherRootScreen> createState() => _TeacherRootScreenState();
}

class _TeacherRootScreenState extends State<TeacherRootScreen> {
  int _selectedIndex = 0;

  // Screens for each tab
  final List<Widget> _screens = const [
    TeacherDashboardScreen(), // Dashboard
    //QRGeneratorScreen(),
    TeacherListSection(),
    TeacherProfileScreen(),

  ];

  // Handle navigation tap
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,

      body: _screens[_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,

        // 🔹 Active / Inactive colors
        selectedItemColor: AppColors.primary,
        unselectedItemColor: isDark ? AppColors.darkTextPrimary :  AppColors.lightTextPrimary,

        // 🔹 Show labels for both
        showUnselectedLabels: true,

        // 🔹 Label styles
        selectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.category),
            activeIcon: Icon(Iconsax.category, color: AppColors.primary),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.scan),
            activeIcon: Icon(Iconsax.scan, color: AppColors.primary),
            label: "Attendance",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.user),
            activeIcon: Icon(Iconsax.user, color: AppColors.primary),
            label: "Profile",
          ),
        ],
      ),

    );
  }
}
