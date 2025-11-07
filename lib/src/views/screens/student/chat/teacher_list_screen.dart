import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_root_screen.dart';
import 'chat_screen.dart';

class TeacherListScreen extends StatelessWidget {

  static const routeName = "/TeacherListScreen";

  const TeacherListScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dummy list of teachers (later load from API)
    final List<Map<String, String>> teachers = [
      {"id": "t1", "name": "Dr. Ali", "subject": "Mathematics","image": "assets/images/image.jpg"},
      {"id": "t2", "name": "Prof. Sara", "subject": "Computer Science","image": "assets/images/image2.jpg"},
      {"id": "t3", "name": "Sir Ahmed", "subject": "Physics","image": "assets/images/image3.jpg"},
    ];

    return Scaffold(
      appBar: AppBar(
          backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
          title: CustomTextWidget(
            text: "Select Teacher to Chat",
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        leading: IconButton(
            onPressed: (){
              Navigator.pushNamed(context, StudentRootScreen.routeName);
            },
            icon: Icon(CupertinoIcons.arrow_left)
        ),
      ),
      body: ListView.builder(
        itemCount: teachers.length,
        itemBuilder: (context, index) {
          final teacher = teachers[index];

          return Container(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: ClipOval(
                child: Image.asset(
                  teacher["image"]!
                ),
              ),
              title: Text(teacher["name"]!),
              subtitle: Text(teacher["subject"]!),
              trailing: const Icon(Icons.chat, color: Colors.blue),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      teacherId: teacher["id"]!,
                      teacherName: teacher["name"]!,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
