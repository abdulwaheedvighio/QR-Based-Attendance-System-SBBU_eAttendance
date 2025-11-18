import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {


  // ✅ Dummy teacher data (you can later replace this with real API data)
  final Map<String, dynamic> dummyData = {
    "name": "Dr. Ali Raza",
    "email": "ali.raza@sbbu.edu.pk",
    "phone": "+92 321 9876543",
    "qualification": "PhD in Computer Science",
    "experience": 12,
    "subjects": ["Artificial Intelligence", "Machine Learning", "Software Engineering"],
    "facultyMember": "Computer Science & IT",
    "cnic": "42101-8765432-1",
    "profileImage":
    "https://cdn-icons-png.flaticon.com/512/3675/3675805.png",
    "about":
    "A passionate educator and researcher with over 12 years of teaching experience in AI and emerging technologies. Dedicated to empowering students with practical knowledge and innovation-driven learning."
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userDetailProvider = Provider.of<UserDetailProvider>(context);
    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: CustomTextWidget(
          text: "Teacher Profile",
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        automaticallyImplyLeading: false,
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
                  backgroundImage:
                  NetworkImage(
                      userDetailProvider.user!.profileImage
                          ?? dummyData['profileImage']),
                ),
                const SizedBox(height: 14),
                CustomTextWidget(
                  text: userDetailProvider.user!.name ?? "Unknown",
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightText,
                ),
                const SizedBox(height: 6),
                CustomTextWidget(
                  text: userDetailProvider.user!.email ?? "unknown@gmail.com",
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
                  title: "Experience",
                  value: "${dummyData["experience"]} yrs",
                  isDark: isDark,
                  textColor: Colors.blue,
                  gradient: [Colors.blue.shade300, Colors.blue.shade700],
                ),
                _buildStateCard(
                  title: "Subjects",
                  value: "${dummyData["subjects"].length}",
                  isDark: isDark,
                  textColor: Colors.purple,
                  gradient: [Colors.purple.shade300, Colors.purple.shade700],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 🔹 Academic Info Section
            _buildInfoSection(
              title: "Academic Info",
              isDark: isDark,
              children: [
                _buildInfoTile(
                  Icons.school,
                  "Qualification",
                  userDetailProvider.user!.qualification ?? "Unknown",
                  isDark,
                ),
                _buildInfoTile(
                  Icons.work,
                  "Faculty",
                  "Faculty of ${userDetailProvider.user!.facultyMember ?? "Unknown"}",
                  isDark,
                ),
              ],
            ),

            // 🔹 Teaching Info Section
            _buildInfoSection(
              title: "Teaching Info",
              isDark: isDark,
              children: [
                _buildInfoTile(
                  Icons.book_outlined,
                  "Subjects",
                  userDetailProvider.user?.subjects!.join("\n ") ?? "",
                  //dummyData["subjects"].join(", "),
                  isDark,
                ),
              ],
            ),

            // 🔹 Contact Info Section
            _buildInfoSection(
              title: "Contact Info",
              isDark: isDark,
              children: [
                _buildInfoTile(
                  Icons.email,
                  "Email",
                  userDetailProvider.user!.email ?? "unknownemail@gmail.com",
                  isDark,
                ),
                _buildInfoTile(
                  Icons.phone,
                  "Phone",
                  userDetailProvider.user!.phoneNumber ?? "Unknown Number",
                  isDark,
                ),
                _buildInfoTile(
                  Icons.credit_card,
                  "CNIC",
                  dummyData["cnic"],
                  isDark,
                ),
              ],
            ),

            // 🔹 About Teacher Section
            _buildInfoSection(
              title: "About Teacher",
              isDark: isDark,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: CustomTextWidget(
                    text: dummyData["about"],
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
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightText,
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
