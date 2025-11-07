import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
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

  // ✅ Dummy data
  final String dummyProfileImage =
      "https://www.pngall.com/wp-content/uploads/5/Profile-PNG-File.png";
  final String adminName = "Dr. Abdul Waheed";
  final int totalTeachers = 12;
  final int totalStudents = 250;
  final int totalClasses = 35;

  @override
  void initState() {
    super.initState();
    now = DateTime.now();

    // ⏰ Live clock update
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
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
    final screenWidth = MediaQuery.of(context).size.width;
    final userProvider = Provider.of<UserDetailProvider>(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // 🔹 Gradient Header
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
              // ✅ Prevent overflow by wrapping in Flexible
              Flexible(
                child: Row(
                  children: [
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomTextWidget(
                            text: "Admin, ${userProvider.user!.name}",
                            fontSize: screenWidth * 0.038,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          CustomTextWidget(
                            text: "SBBU Management Panel",
                            fontSize: screenWidth * 0.032,
                            color: Colors.white70,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white24,
                child: const Icon(Icons.settings, color: Colors.white),
              ),
            ],
          ),
        ),

        // 🔹 Dashboard Stats
        Positioned(
          top: 140,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(8.0),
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
                    Flexible(
                      child: CustomTextWidget(
                        text: DateFormat('EEE, dd MMM yyyy').format(now),
                        color: widget.isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightText,
                        fontSize: 14,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                      ),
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

                // Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat(totalTeachers.toString(), "Teachers", AppColors.success),
                    _buildStat(totalStudents.toString(), "Students", AppColors.warning),
                    _buildStat(totalClasses.toString(), "Classes", AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 🔹 Helper method for Stats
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
          color: widget.isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightText,
        ),
      ],
    );
  }
}
