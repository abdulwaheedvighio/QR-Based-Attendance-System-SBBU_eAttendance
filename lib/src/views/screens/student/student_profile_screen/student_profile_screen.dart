import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  @override
  Widget build(BuildContext context) {
    const String name = "Abdul Waheed Wighio";
    const String rollNumber = "BSIT-22-54";
    const String email = "22bsit54@student.sbbusba.edu.pk";
    const String phone = "+92 331 1234567";
    const String department = "Department of Computer Science";
    const String program = "BS Information Technology";
    const String semester = "6th Semester - Section A";
    const String cnic = "42101-1234567-8";
    const String profileImage =
        "https://res.cloudinary.com/drnuhbjsk/image/upload/v1755625106/user_profiles/en9cooa8ckiaqhplno3i.jpg";
    const int attendance = 92;
    const int courses = 5;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userDetailProvider = Provider.of<UserDetailProvider>(context,listen: false);
    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: CustomTextWidget(
          text: "Student Profile",
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(Icons.edit_note_outlined,
                size: 32, color: AppColors.primary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            // 🔹 Profile Header
            Column(
              children: [
                CircleAvatar(
                  radius: 65,
                  backgroundImage: NetworkImage(userDetailProvider.user!.profileImage ?? ""),
                ),
                const SizedBox(height: 14),
                CustomTextWidget(
                  text: userDetailProvider.user!.name,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color:
                  isDark ? AppColors.darkTextPrimary : AppColors.lightText,
                ),
                const SizedBox(height: 6),
                CustomTextWidget(
                  text: "Roll No: ${userDetailProvider.user!.rollNumber}",
                  color: Colors.grey,
                  fontSize: 15,
                ),
                const SizedBox(height: 6),
                CustomTextWidget(
                  text: userDetailProvider.user!.email,
                  color: Colors.grey,
                  fontSize: 14,
                ),
                const SizedBox(height: 16),
                Divider(
                  color: Colors.grey.withOpacity(0.3),
                  thickness: 1,
                  indent: 40,
                  endIndent: 40,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 🔹 Stats Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStateCard(
                  title: "Attendance",
                  value: "$attendance%",
                  isDark: isDark,
                  textColor: Colors.green,
                  gradient: [Colors.green.shade300, Colors.green.shade700],
                ),
                _buildStateCard(
                  title: "Courses",
                  value: "$courses",
                  isDark: isDark,
                  textColor: Colors.orange,
                  gradient: [Colors.orange.shade300, Colors.orange.shade700],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 🔹 Academic Info Section
            _buildInfoSection(
              title: "Academic Info",
              isDark: isDark,
              children: [
                _buildInfoTile(Icons.school, "Program", userDetailProvider.user!.department ?? "Unknown", isDark),
                _buildInfoTile(Icons.book, "Department", department, isDark),
                _buildInfoTile(
                    Icons.class_, "Semester & Section", semester, isDark),
              ],
            ),

            // 🔹 Contact Info Section
            _buildInfoSection(
              title: "Contact Info",
              isDark: isDark,
              children: [
                _buildInfoTile(Icons.email, "Email", userDetailProvider.user!.email, isDark),
                _buildInfoTile(Icons.phone, "Phone", userDetailProvider.user!.phoneNumber ?? "Unknown", isDark),
                _buildInfoTile(Icons.credit_card, "CNIC", cnic, isDark),
              ],
            ),

            // 🔹 About Student Section
            _buildInfoSection(
              title: "About Student",
              isDark: isDark,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: CustomTextWidget(
                    text:
                    "A passionate learner in technology and software development. Regularly attends classes and actively participates in projects, workshops, and seminars.",
                    fontSize: 15,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightText,
                    textAlign: TextAlign.justify,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Info Section Widget
  Widget _buildInfoSection({
    required String title,
    required bool isDark,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextWidget(
                text: title,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color:
                isDark ? AppColors.darkTextPrimary : AppColors.lightText,
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Info Tile Widget
  Widget _buildInfoTile(
      IconData icon, String title, String value, bool isDark) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withOpacity(0.1),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: CustomTextWidget(
        text: title,
        fontSize: 14,
        color: Colors.grey,
      ),
      subtitle: CustomTextWidget(
        text: value,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
      ),
    );
  }
}

// 🔹 Stats Card Widget
class _buildStateCard extends StatelessWidget {
  const _buildStateCard({
    super.key,
    required this.isDark,
    required this.title,
    required this.value,
    required this.textColor,
    required this.gradient,
  });

  final bool isDark;
  final String title;
  final String value;
  final Color textColor;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 90,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14.0),
        boxShadow: [
          BoxShadow(
            color: gradient.last.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomTextWidget(
            text: title,
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          const SizedBox(height: 8),
          CustomTextWidget(
            text: value,
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ],
      ),
    );
  }
}
