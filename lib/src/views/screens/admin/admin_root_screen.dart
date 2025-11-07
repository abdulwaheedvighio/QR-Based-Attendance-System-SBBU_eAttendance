import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/admin_dashboard_screen/admin_dashboard_screen.dart';

class AdminRootScreen extends StatefulWidget {
  static const routeName = "/AdminRootScreen";

  const AdminRootScreen({super.key});

  @override
  State<AdminRootScreen> createState() => _AdminRootScreenState();
}

class _AdminRootScreenState extends State<AdminRootScreen> {
  int _selectedIndex = 0;

  // Screens for each tab
  final List<Widget> _screens = const [
    AdminDashboardScreen(), // Dashboard
    // QRGeneratorScreen(),
    Center(child: Text("Student Manage Screen")),
    Center(child: Text("Teacher Manage Screen")),
    Center(child: Text("Admin Profile Screen")),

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
            icon: Icon(Iconsax.teacher),
            activeIcon: Icon(Iconsax.teacher, color: AppColors.primary),
            label: "Teachers",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.people),
            activeIcon: Icon(Iconsax.people, color: AppColors.primary),
            label: "Students",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.setting),
            activeIcon: Icon(Iconsax.setting, color: AppColors.primary),
            label: "Profile",
          ),
        ],


      ),

    );
  }
}
