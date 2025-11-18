import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/attendance_screen/attendance_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/chat_screens/teacher_list_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/qr_code_scanner_screen/qr_code_scanner_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_attendance_history/student_attendance_history_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_dashboard_screen/widget/student_header_widget.dart';


class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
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
            // _buildHeader(context, isDark),
            StudentHeaderWidget(isDark: isDark),
            const SizedBox(height: 120),

            // ==== ACTION BUTTONS ====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      context: context,
                      icon: Icons.calendar_today,
                      label: "Attendance",
                      onTab: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context)=> AttendanceTableScreen()));
                      },
                    ),
                  ),
                  SizedBox(width: 7,),
                  Expanded(
                    child: _buildActionButton(
                      context: context,
                      icon: Icons.chat,
                      label: "Chat",
                      onTab: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context)=> TeacherListScreen()));
                        //Navigator.pushNamed(context, TeacherListScreen.routeName);
                      },
                    ),
                  ),
                  SizedBox(width: 7,),
                  Expanded(
                    child: _buildActionButton(
                      context: context,
                      icon: Icons.history,
                      label: "History",
                      onTab: () {

                        Navigator.pushNamed(context, StudentAttendanceHistoryScreen.routeName);
                      },
                    ),
                  ),
                  SizedBox(width: 7,),
                  Expanded(
                    child: _buildActionButton(
                      context: context,
                      icon: Icons.qr_code_scanner,
                      label: "Scan",
                      onTab: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context)=> QRCodeScannerScreen()));
                       // Navigator.pushNamed(context, QRCodeScannerScreen.routeName);
                        // Get.to(() => QRCodeScannerScreen());
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ==== RECENT ACTIVITY ====
            _buildRecentActivity(context, isDark),
          ],
        ),
      ),
    );
  }

  // ======================= HEADER ======================
  Widget _buildHeader(BuildContext context, bool isDark) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Gradient Header
        Container(
          height: 200,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.darkBackground,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage("assets/images/image.jpg"),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomTextWidget(
                        text: "Hello, Waheed",
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      CustomTextWidget(
                        text: "Welcome Back 👋",
                        fontSize: screenWidth * 0.032,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ],
              ),
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white24,
                child: const Icon(Icons.notifications, color: Colors.white),
              ),
            ],
          ),
        ),

        // Attendance Card
        Positioned(
          top: 140,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(5.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title + Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomTextWidget(
                      text: "Attendance",
                      color:
                      isDark ? AppColors.darkTextPrimary : AppColors.lightText,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                    CustomTextWidget(
                      text: DateFormat('EEE, dd MMM yyyy').format(now),
                      color:
                      isDark ? AppColors.darkTextPrimary : AppColors.lightText,
                      fontSize: 14,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Time
                CustomTextWidget(
                  text: DateFormat('hh:mm:ss a').format(now),
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(height: 16),

                // Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildAttendanceStat("18", "Present", AppColors.success),
                    _buildAttendanceStat("2", "Absent", AppColors.error),
                    _buildAttendanceStat("20", "Total", AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ======================= STATS ======================
  Widget _buildAttendanceStat(String value, String label, Color color) {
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
  Widget _buildActionButton({required BuildContext context, required IconData icon, required String label,required VoidCallback onTab}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTab,
      child: Container(
        width: 95,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(5.0),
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
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            CustomTextWidget(
              text: label,
              fontSize: screenWidth * 0.030,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
              fontWeight: FontWeight.w300,
            ),
          ],
        ),
      ),
    );
  }

  // ======================= RECENT ACTIVITY ======================
  Widget _buildRecentActivity(BuildContext context, bool isDark) {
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

          // Example Activity Card
          _buildActivityCard("Marked Present", "08:30 AM"),
          _buildActivityCard("Missed Class", "Yesterday"),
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
}
