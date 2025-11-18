import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/subjects_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class AdminHeaderWidget extends StatefulWidget {
  final bool isDark;

  const AdminHeaderWidget({super.key, required this.isDark});

  @override
  State<AdminHeaderWidget> createState() => _AdminHeaderWidgetState();
}

class _AdminHeaderWidgetState extends State<AdminHeaderWidget> {
  late DateTime now;
  late Timer timer;

  int totalTeachers = 0;
  int totalStudents = 0;
  int totalClasses = 0;

  @override
  void initState() {
    super.initState();
    now = DateTime.now();

    // ⏰ Live clock
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        now = DateTime.now();
      });
    });

    // 📡 Fetch teacher and student count using AuthService
    fetchCounts();
  }

  Future<void> fetchCounts() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final subjectService = Provider.of<SubjectService>(context,listen: false);
    try {
      // ✅ Teachers
      final teacherModel = await authService.getAllTeachers(context);
      if (teacherModel != null) {
        setState(() {
          totalTeachers = teacherModel.teachers?.length ?? 0;
        });
      }

      final subjectList = await subjectService.getAllSubjects(context);
      if (subjectList != null) {
        setState(() {
          totalClasses = subjectList.length; // direct list ka length
        });
      }



      // ✅ Students
      final studentModel = await authService.getAllStudents(context);
      if (studentModel != null) {
        setState(() {
          totalStudents = studentModel.students?.length ?? 0;
        });
      }
    } catch (e) {
      debugPrint("Error fetching counts via AuthService: $e");
    }
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final userProvider = Provider.of<UserDetailProvider>(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // 🔹 Header Gradient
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
              Flexible(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: userProvider.user?.profileImage != null &&
                          userProvider.user!.profileImage!.isNotEmpty
                          ? NetworkImage(userProvider.user!.profileImage!)
                          : null,
                      child: userProvider.user?.profileImage == null ||
                          userProvider.user!.profileImage!.isEmpty
                          ? const Icon(Icons.person, size: 30)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomTextWidget(
                            text: "Admin, ${userProvider.user?.name ?? 'Admin'}",
                            fontSize: screenWidth * 0.038,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          CustomTextWidget(
                            text: "SBBU Management Panel",
                            fontSize: screenWidth * 0.032,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white24,
                child: Icon(Icons.settings, color: Colors.white),
              ),
            ],
          ),
        ),

        // 🔹 Stats Box
        Positioned(
          top: 140,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(8),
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
                      text: "Dashboard Overview",
                      color: widget.isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightText,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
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

                CustomTextWidget(
                  text: DateFormat('hh:mm:ss a').format(now),
                  color: widget.isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightText,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat(totalTeachers.toString(), "Teachers", Colors.green),
                    _buildStat(totalStudents.toString(), "Students", Colors.orange),
                    _buildStat(totalClasses.toString(), "Classes", Colors.blue),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStat(String value, String label, Color color) {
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
          fontSize: 14,
          color: widget.isDark ? AppColors.darkTextPrimary : AppColors.lightText,
        ),
      ],
    );
  }
}
