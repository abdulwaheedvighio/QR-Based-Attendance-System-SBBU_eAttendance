import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/model/students_model.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_student/student_detail_screen.dart';

class StudentListSection extends StatefulWidget {
  const StudentListSection({super.key});

  @override
  State<StudentListSection> createState() => _StudentListSectionState();
}

class _StudentListSectionState extends State<StudentListSection> {
  bool _loading = true;
  List<Students> _students = [];

  @override
  void initState() {
    super.initState();
    _fetchStudents();
  }

  Future<void> _fetchStudents() async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final StudentModel? response = await authService.getAllStudents(context);

      if (response != null && response.students != null) {
        setState(() {
          _students = response.students!;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint("❌ Error fetching students: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_students.isEmpty) {
      return const Center(
        child: Text(
          "No students found.",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchStudents,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _students.length,
        itemBuilder: (context, index) {
          final student = _students[index];
          return Card(
            color: isDark ? AppColors.darkCard : Colors.white,
            elevation: 4,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              onTap: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudentDetailScreen(student: student),
                  ),
                );
              },
              leading: CircleAvatar(
                radius: 25,
                backgroundColor:
                isDark ? AppColors.primary.withOpacity(0.2) : Colors.grey[200],
                backgroundImage: (student.profileImage != null &&
                    student.profileImage!.isNotEmpty)
                    ? NetworkImage(student.profileImage!)
                    : const AssetImage("assets/images/default_user.png")
                as ImageProvider,
              ),
              title: Text(
                student.studentName ?? 'N/A',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              subtitle: Text(
                "${student.department ?? 'N/A'} • ${student.semester ?? 'N/A'}",
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                  fontSize: 13,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Iconsax.trash, color: Colors.redAccent),
                onPressed: () {
                  // 🔜 TODO: Add deleteStudent logic here
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
