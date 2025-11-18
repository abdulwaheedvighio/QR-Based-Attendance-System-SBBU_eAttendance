import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart' show AppColors;
import 'package:sbbu_e_attendance/src/views/screens/admin/add_student/student_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_teacher/teacher_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/admin_announcement_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/attendance_report/student_attendance_report.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/manage_department_screen/manage_department_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/semester/semester_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/subjects/add_subjects_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/widget/admin_header_widget.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late DateTime now;
  late Timer timer;
  late double screenWidth;

  @override
  void initState() {
    super.initState();
    now = DateTime.now();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ==== HEADER SECTION ====
            AdminHeaderWidget(isDark: isDark),
            const SizedBox(height: 130),

            // ==== ACTION BUTTONS ====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  // ---- FIRST ROW ----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          context: context,
                          icon: Icons.school,
                          label: "Teachers",
                          onTab: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context)=>TeacherManagementScreen(),
                                ),
                            );
                            //Navigator.pushNamed(context, TeacherManagementScreen.routeName);
                            //Get.to(() => const ManageTeachersScreen());
                          },
                        ),
                      ),
                      Expanded(
                        child: _buildActionButton(
                          context: context,
                          icon: Icons.people,
                          label: "Students",
                          onTab: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context)=>StudentManagementScreen(),
                                ),
                            );
                            //Navigator.pushNamed(context, StudentManagementScreen.routeName);

                            //Get.to(() => const ManageStudentsScreen());
                          },
                        ),
                      ),
                      Expanded(
                        child: _buildActionButton(
                          context: context,
                          icon: Icons.bar_chart,
                          label: "Reports",
                          onTab: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context)=> AdminAttendanceReportScreen()));
                            //Get.to(() => const AdminReportsScreen());
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ---- SECOND ROW ----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          context: context,
                          icon: Icons.announcement,
                          label: "Subjects",
                          onTab: () {
                           // Get.to(() => const AdminAnnouncementScreen());
                            //Navigator.pushNamed(context, SubjectsManagementScreen.routeName);
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => SubjectsManagementScreen(),
                                ),
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: _buildActionButton(
                          context: context,
                          icon: Icons.chat,
                          label: "Semester",
                          onTab: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context)=>SemesterManagementScreen(),
                                ),
                            );
                           // Get.to(() => const AdminChatScreen());
                           // Navigator.pushNamed(context, SemesterManagementScreen.routeName);
                          },
                        ),
                      ),
                      Expanded(
                        child: _buildActionButton(
                          context: context,
                          icon: Icons.campaign, // 📣 Better announcement icon
                          label: "Announcement",
                          onTab: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => AdminAnnouncementScreen()),
                            );
                          },
                        ),
                      ),

                    ],
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          context: context,
                          icon: Icons.apartment,
                          label: "Departments",
                          onTab: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context)=> ManageDepartmentScreen(),
                                ),
                            );
                           // Navigator.pushNamed(context, ManageDepartmentScreen.routeName);
                          },
                        ),

                      ),
                      // Expanded(
                      //   child: _buildActionButton(
                      //     context: context,
                      //     icon: Icons.chat,
                      //     label: "Chat",
                      //     onTab: () {
                      //       // Get.to(() => const AdminChatScreen());
                      //     },
                      //   ),
                      // ),
                      // Expanded(
                      //   child: _buildActionButton(
                      //     context: context,
                      //     icon: Icons.settings,
                      //     label: "Settings",
                      //     onTab: () {
                      //       // Admin Settings
                      //     },
                      //   ),
                      // ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ==== RECENT ACTIVITY ====
            _buildRecentActivity(isDark),
          ],
        ),
      ),
    );
  }


  // ======================= STATS ======================
  Widget _buildStat(String value, String label, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: color.withOpacity(0.15),
          child: CustomTextWidget(
            text: value,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 6),
        CustomTextWidget(
          text: label,
          fontSize: 14,
          color: color,
        ),
      ],
    );
  }

  // ======================= ACTION BUTTON ======================
  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTab,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTab,
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(2.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 26),
            const SizedBox(height: 6),
            CustomTextWidget(
              text: label,
              fontSize: screenWidth * 0.027,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
              fontWeight: FontWeight.w400,
            ),
          ],
        ),
      ),
    );
  }

  // ======================= RECENT ACTIVITY ======================
  Widget _buildRecentActivity(bool isDark) {
    final activities = [
      {"title": "New Teacher Added", "time": "Today"},
      {"title": "50 Students Registered", "time": "Yesterday"},
      {"title": "Class Schedule Updated", "time": "2 days ago"},
    ];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextWidget(
            text: "Recent Activity",
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
          ),
          const SizedBox(height: 12),
          ...activities.map(
                (activity) => _buildActivityCard(
              activity["title"]!,
              activity["time"]!,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(String title, String time) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomTextWidget(
            text: title,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
          ),
          CustomTextWidget(
            text: time,
            fontSize: 13,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
          ),
        ],
      ),
    );
  }



  // ====================== ADD DEPARTMENT MODAL ======================
  void _showAddDepartmentModal(BuildContext context) {
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Add New Department",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Department Name
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: "Department Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Department Code
                  TextField(
                    controller: codeController,
                    decoration: InputDecoration(
                      labelText: "Department Code",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Description
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: "Description (optional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () async {
                        final name = nameController.text.trim();
                        final code = codeController.text.trim();
                        final desc = descController.text.trim();

                        if (name.isEmpty || code.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please fill all required fields."),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // 🔥 Call Provider API
                        final departmentService = Provider.of<DepartmentServices>(
                          context,
                          listen: false,
                        );

                        final success = await departmentService.addDepartment(
                          context: context,
                          name: name,
                          code: code,
                          description: desc,
                        );

                        if (success) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Department added successfully!"),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(departmentService.errorMessage ??
                                  "Failed to add department."),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        "Add Department",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

}
