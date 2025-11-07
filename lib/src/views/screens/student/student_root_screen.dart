import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_dashboard_screen/student_dashboard_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_profile_screen/student_profile_screen.dart' show StudentProfileScreen;


class StudentRootScreen extends StatefulWidget {
  static const routeName = "/StudentRootScreen";

  const StudentRootScreen({super.key});

  @override
  State<StudentRootScreen> createState() => _StudentRootScreenState();
}

class _StudentRootScreenState extends State<StudentRootScreen> {
  int _selectedIndex = 0;

  // Screens for each tab
  final List<Widget> _screens = [
    StudentDashboardScreen(),// Home
    const Center(child: Text("QR Scanner Screen")), // Attendance scanner
    const Center(child: Text("Attendance Record Screen")), // Student attendance
    const Center(child: Text("Notifications Screen")), // Alerts & updates
    StudentProfileScreen(), // Alerts & updates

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
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurface,
        showUnselectedLabels: true,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.home),
            activeIcon: Icon(Iconsax.home_15,color: AppColors.primary,), // filled version
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.scan), // qr code scanner
            activeIcon: Icon(Iconsax.scan_barcode),
            label: "QR",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.tick_circle),
            activeIcon: Icon(Iconsax.tick_circle5),
            label: "Attendance",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.notification),
            activeIcon: Icon(Iconsax.notification5),
            label: "Alerts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.user),
            activeIcon: Icon(Iconsax.user),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
