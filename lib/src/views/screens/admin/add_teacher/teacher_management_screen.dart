import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_teacher/TeacherListSection.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_teacher/add_teacher_screen.dart';

class TeacherManagementScreen extends StatefulWidget {
  static const routeName = "/TeacherManagementScreen";
  const TeacherManagementScreen({super.key});

  @override
  State<TeacherManagementScreen> createState() =>
      _TeacherManagementScreenState();
}

class _TeacherManagementScreenState extends State<TeacherManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,

      // 🌈 Gradient AppBar (no overflow)
      appBar: AppBar(
        toolbarHeight: 80,
        automaticallyImplyLeading: false,
        elevation: 6,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [AppColors.primary.withOpacity(0.85), Colors.black]
                  : [AppColors.primary, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius:
            const BorderRadius.vertical(bottom: Radius.circular(22)),
          ),
        ),
        title: const Padding(
          padding: EdgeInsets.only(top: 12.0),
          child: Text(
            "Teacher Management",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 20,
              letterSpacing: 0.5,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(55),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicator: BoxDecoration(
                //color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              labelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              tabs: const [
                Tab(
                  icon: Icon(Icons.person_add_alt_1_rounded),
                  text: "Add Teacher",
                ),
                Tab(
                  icon: Icon(Icons.groups_2_rounded),
                  text: "All Teachers",
                ),
              ],
            ),
          ),
        ),
      ),

      // 🧩 Main Content Area
      body: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          // boxShadow: [
          //   BoxShadow(
          //     color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.2),
          //     blurRadius: 6,
          //     offset: const Offset(0, 3),
          //   ),
          // ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: TabBarView(
            controller: _tabController,
            children: const [
              AddTeacherScreen(),
              TeacherListSection(),
            ],
          ),
        ),
      ),
    );
  }
}
