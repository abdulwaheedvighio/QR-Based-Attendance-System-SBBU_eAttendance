import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_dashboard_screen/teacher_dashboard_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_profile_screen/teacher_profile_screen.dart';

class TeacherRootScreen extends StatefulWidget {
  static const routeName = "/TeacherRootScreen";

  const TeacherRootScreen({super.key});

  @override
  State<TeacherRootScreen> createState() => _TeacherRootScreenState();
}

class _TeacherRootScreenState extends State<TeacherRootScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    TeacherDashboardScreen(),
    Center(child: Text("Attendance", style: TextStyle(fontSize: 20))),
    TeacherProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor:
        isDark ? AppColors.darkCard : AppColors.lightCard,
        selectedItemColor: AppColors.primary,
        unselectedItemColor:
        isDark ? AppColors.lightCard : AppColors.darkCard,
        showSelectedLabels: false, // 🔥 no title
        showUnselectedLabels: false, // 🔥 no title
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.category),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.scan),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.user),
            label: '',
          ),
        ],
      ),
    );
  }
}
