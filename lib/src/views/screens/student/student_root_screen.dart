import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/attendance_screen/attendance_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_dashboard_screen/student_dashboard_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_profile_screen/student_profile_screen.dart';

class StudentRootScreen extends StatefulWidget {
  static const routeName = "/StudentRootScreen";

  const StudentRootScreen({super.key});

  @override
  State<StudentRootScreen> createState() => _StudentRootScreenState();
}

class _StudentRootScreenState extends State<StudentRootScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    StudentDashboardScreen(),
    AttendanceTableScreen(),
    Center(child: Text("Notifications Screen")),
    StudentProfileScreen(),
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
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        selectedItemColor: AppColors.primary,
        unselectedItemColor:
        isDark ? AppColors.lightCard : AppColors.darkCard,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        items: const [
          BottomNavigationBarItem(icon: Icon(Iconsax.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Iconsax.tick_circle), label: ''),
          BottomNavigationBarItem(icon: Icon(Iconsax.notification), label: ''),
          BottomNavigationBarItem(icon: Icon(Iconsax.user), label: ''),
        ],
      ),
    );
  }
}
