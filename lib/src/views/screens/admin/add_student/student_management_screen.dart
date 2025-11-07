import 'package:flutter/material.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_student/add_student_section.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_student/student_list_screen.dart';

class StudentManagementScreen extends StatefulWidget {
  static const routeName = "/StudentManagementScreen";
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() => _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen>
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

      // 🌈 Gradient AppBar like TeacherManagementScreen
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
            "Student Management",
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
                borderRadius: BorderRadius.circular(14),
              ),
              labelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              tabs: const [
                Tab(
                  icon: Icon(Icons.person_add_alt_1_rounded),
                  text: "Add Student",
                ),
                Tab(
                  icon: Icon(Icons.groups_2_rounded),
                  text: "All Students",
                ),
              ],
            ),
          ),
        ),
      ),

      // 🧩 Main Content (Card Style)
      body: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          //color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),

        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: TabBarView(
            controller: _tabController,
            children: const [
              AddStudentSection(),
              StudentListSection(),
            ],
          ),
        ),
      ),
    );
  }
}
