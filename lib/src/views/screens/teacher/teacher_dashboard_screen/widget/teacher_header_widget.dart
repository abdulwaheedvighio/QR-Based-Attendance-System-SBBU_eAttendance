import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/announcement_screen.dart';


class TeacherHeaderWidget extends StatefulWidget {
  final bool isDark;

  const TeacherHeaderWidget({super.key, required this.isDark});

  @override
  State<TeacherHeaderWidget> createState() => _TeacherHeaderWidgetState();
}

class _TeacherHeaderWidgetState extends State<TeacherHeaderWidget> {
  late DateTime now;
  Timer? timer;

  // 🔹 Dummy Student Data
  final String name = "Abdul Waheed Wighio";
  final String profileImage =
      "https://res.cloudinary.com/drnuhbjsk/image/upload/v1755625106/user_profiles/en9cooa8ckiaqhplno3i.jpg";
  final String facultyMember = "Computer Science";

  @override
  void initState() {
    super.initState();
    now = DateTime.now();

    /// ✅ Har 1 second baad update karega
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel(); // ✅ memory leak avoid
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final userProvider = Provider.of<UserDetailProvider>(context);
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
                  // 🔹 Profile Image
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: userProvider.user!.profileImage != null && userProvider.user!.profileImage!.isNotEmpty
                        ? NetworkImage(userProvider.user!.profileImage!)
                        : null, // agar image nahi, to null
                    child: userProvider.user!.profileImage == null || userProvider.user!.profileImage!.isEmpty
                        ? Icon(Icons.person, size: 30)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 🔹 Student Name
                      CustomTextWidget(
                        text: userProvider.user!.name,
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      // 🔹 Faculty Member
                      CustomTextWidget(
                        text: "Faculty of ${userProvider.user!.facultyMember}",
                        fontSize: screenWidth * 0.032,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ],
              ),
              // 🔹 Settings Icon
              GestureDetector(
                onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context)=> AnnouncementListScreen()));
                },
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white24,
                  child: const Icon(Icons.notifications_sharp, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        // Attendance Stats Card
        Positioned(
          top: 140,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkCard : Colors.white,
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
                      text: "Today’s Classes",
                      color: widget.isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightText,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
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
                const SizedBox(height: 8),

                // Time
                CustomTextWidget(
                  text: DateFormat('hh:mm:ss a').format(now),
                  color: widget.isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightText,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(height: 16),

                // Stats Row with dummy data
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildAttendanceStat("5", "Today", AppColors.success),
                    _buildAttendanceStat("25", "Week", AppColors.warning),
                    _buildAttendanceStat("120", "Month", AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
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
        CustomTextWidget(
          text: label,
          fontSize: 14,
          color: widget.isDark ? AppColors.darkTextPrimary : AppColors.lightText,
        ),
      ],
    );
  }
}
