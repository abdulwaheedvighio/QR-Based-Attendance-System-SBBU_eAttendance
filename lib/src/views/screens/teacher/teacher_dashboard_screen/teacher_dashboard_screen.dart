import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/announcement_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/attendance_screen/attendance_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/chat/student_list_screen/student_list_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/classes/teacher_classes_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/qr_code_generate/teacher_qr_code_generate_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_dashboard_screen/widget/teacher_header_widget.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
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
            TeacherHeaderWidget(isDark: isDark),
            const SizedBox(height: 120),

            // ==== ACTION BUTTONS ====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  // ---- FIRST WRAP (instead of Row) ----
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildActionButton(
                        context: context,
                        icon: Icons.group,
                        label: "Classes",
                        onTab: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context)=> TeacherClassesTimetableScreen()));
                        },
                      ),
                      _buildActionButton(
                        context: context,
                        icon: Icons.qr_code,
                        label: "QR-Code",
                        onTab: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context)
                                  => QRCodeGeneratorScreen()));
                        },
                      ),
                      _buildActionButton(
                        context: context,
                        icon: Iconsax.notification, // ✅ Iconsax notification icon
                        label: "Notification",     // ✅ Better label for notifications
                        onTab: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AnnouncementListScreen(),
                            ),
                          );
                        },
                      ),

                    ],
                  ),

                  const SizedBox(height: 20),

                  // ---- SECOND WRAP ----
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildActionButton(
                        context: context,
                        icon: Iconsax.calendar_tick, // ✅ Iconsax icon for attendance
                        label: "Attendance",    // ✅ Better label instead of just "Attendance"
                        onTab: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AttendanceTableScreen(),
                            ),
                          );
                        },
                      ),
                      _buildActionButton(
                        context: context,
                        icon: Icons.chat_bubble_outline,
                        label: "Chat",
                        onTab: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context)=> StudentListScreen()));
                         // Navigator.pushNamed(context, StudentListScreen.routeName);
                        },
                      ),
                      _buildActionButton(
                        context: context,
                        icon: Icons.settings,
                        label: "Settings",
                        onTab: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                backgroundColor: AppColors.primary,
                                content: CustomTextWidget(
                                  text: "Coming Soon",
                                  color: AppColors.darkTextPrimary,
                                ),
                            ),
                          );
                        },
                      ),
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
        width: MediaQuery.of(context).size.width * 0.28, // Responsive width
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(4.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            CustomTextWidget(
              text: label,
              fontSize: screenWidth * 0.03,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
              fontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }

  // ======================= RECENT ACTIVITY ======================
  Widget _buildRecentActivity(bool isDark) {
    final activities = [
      {"title": "Attendance taken for BSCS-6", "time": "08:30 AM"},
      {"title": "Class Cancelled (Maths)", "time": "Yesterday"},
      {"title": "Uploaded Quiz Results", "time": "2 days ago"},
    ];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextWidget(
            text: "Recent Activity",
            fontSize: 17,
            fontWeight: FontWeight.w500,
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
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: CustomTextWidget(
              text: title,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
            ),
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
}
