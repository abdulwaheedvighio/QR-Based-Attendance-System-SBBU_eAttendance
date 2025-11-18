import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/attendance_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/announcement_screen.dart';

class StudentHeaderWidget extends StatefulWidget {
  final bool isDark;

  const StudentHeaderWidget({super.key, required this.isDark});

  @override
  State<StudentHeaderWidget> createState() => _StudentHeaderWidgetState();
}

class _StudentHeaderWidgetState extends State<StudentHeaderWidget> {
  late DateTime now;
  Timer? timer;

  List<AttendanceModel> attendanceList = [];
  bool isLoading = true;
  int totalPresent = 0;
  int totalAbsent = 0;
  int totalTotal = 0;


  @override
  void initState() {
    super.initState();
    now = DateTime.now();
    _fetchAttendanceStats(); // 👈 added this
    // ⏰ Update every second
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => now = DateTime.now());
    });
  }

  Future<void> _fetchAttendanceStats() async {
    final attendanceService = Provider.of<AttendanceService>(context, listen: false);
    final result = await attendanceService.getAttendance(context: context);

    if (mounted) {
      setState(() {
        attendanceList = result;
        totalPresent = attendanceList.where((e) => e.status?.toLowerCase() == "present").length;
        totalAbsent = attendanceList.where((e) => e.status?.toLowerCase() == "absent").length;
        totalTotal = attendanceList.length;
        isLoading = false;
      });
    }
  }


  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Widget _buildAttendanceStat(String value, String label, Color color) {
    return Column(
      children: [
        CustomTextWidget(
          text: value,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        const SizedBox(height: 4),
        CustomTextWidget(
          text: label,
          fontSize: 13,
          color: widget.isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightText,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserDetailProvider>(context);
    final user = userProvider.user!;
    final width = MediaQuery.of(context).size.width;


    return Stack(
      clipBehavior: Clip.none,
      children: [
        // 🔹 Header background with gradient
        Container(
          height: 200,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.darkBackground],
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
              // 🔹 Profile Info
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: (user.profileImage != null && user.profileImage!.isNotEmpty)
                        ? NetworkImage(user.profileImage!)
                        : null,
                    child: (user.profileImage == null || user.profileImage!.isEmpty)
                        ? const Icon(Icons.person, size: 30, color: Colors.white)
                        : null,
                    backgroundColor: Colors.white24,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomTextWidget(
                        text: "Hi, ${user.name}",
                        fontSize: width * 0.042,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      CustomTextWidget(
                        text: "Welcome Back 👋",
                        fontSize: width * 0.032,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context)=> AnnouncementListScreen()));
                },
                child: const CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.notifications, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        // 🔹 Attendance Card
        Positioned(
          top: 140,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(2.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Title & Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomTextWidget(
                      text: "Attendance",
                      color: widget.isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightText,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    CustomTextWidget(
                      text: DateFormat('EEE, dd MMM yyyy').format(now),
                      color: widget.isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightText,
                      fontSize: 14,
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // 🔹 Live Clock
                CustomTextWidget(
                  text: DateFormat('hh:mm:ss a').format(now),
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 16),

                // 🔹 Attendance Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildAttendanceStat("$totalPresent", "Present", AppColors.success),
                    _buildAttendanceStat("$totalAbsent", "Absent", AppColors.error),
                    _buildAttendanceStat("$totalTotal", "Total", AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
