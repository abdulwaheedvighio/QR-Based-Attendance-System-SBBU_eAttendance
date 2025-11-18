import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_student/student_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_teacher/teacher_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/admin_dashboard_screen/admin_dashboard_screen.dart';

class AdminRootScreen extends StatefulWidget {
  static const routeName = "/AdminRootScreen";

  const AdminRootScreen({super.key});

  @override
  State<AdminRootScreen> createState() => _AdminRootScreenState();
}

class _AdminRootScreenState extends State<AdminRootScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    AdminDashboardScreen(),
    TeacherManagementScreen(),
    StudentManagementScreen(),
    Center(child: Text("Admin Profile Screen")),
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
          BottomNavigationBarItem(icon: Icon(Iconsax.category), label: ''),
          BottomNavigationBarItem(icon: Icon(Iconsax.teacher), label: ''),
          BottomNavigationBarItem(icon: Icon(Iconsax.people), label: ''),
          BottomNavigationBarItem(icon: Icon(Iconsax.setting), label: ''),
        ],
      ),
    );
  }
}
