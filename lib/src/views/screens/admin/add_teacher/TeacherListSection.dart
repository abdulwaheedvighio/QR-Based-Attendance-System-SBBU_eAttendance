import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/model/teacher_model.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class TeacherListSection extends StatefulWidget {
  const TeacherListSection({super.key});

  @override
  State<TeacherListSection> createState() => _TeacherListSectionState();
}

class _TeacherListSectionState extends State<TeacherListSection> {
  bool _loading = true;
  List<Teachers> _teachers = [];

  @override
  void initState() {
    super.initState();
    _fetchTeachers();
  }

  Future<void> _fetchTeachers() async {
    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      await auth.getAllTeachers(context); // ✅ just await it

      setState(() {
        _teachers = auth.teacher; // ✅ use the list stored in AuthService
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Fetch Error: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_teachers.isEmpty) {
      return const Center(child: Text("No teachers found"));
    }

    return RefreshIndicator(
      onRefresh: _fetchTeachers,
      child: ListView.builder(
        padding: const EdgeInsets.all(5),
        itemCount: _teachers.length,
        itemBuilder: (context, i) {
          final t = _teachers[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : Colors.grey.shade300,
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              leading: CircleAvatar(
                radius: 26,
                backgroundImage: (t.profileImage != null &&
                    t.profileImage!.isNotEmpty)
                    ? NetworkImage(t.profileImage!)
                    : const AssetImage("assets/images/default_user.png")
                as ImageProvider,
              ),
              title: Text(
                t.teacherName ?? 'N/A',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87),
              ),
              subtitle: Text(
                "${t.facultyMember ?? 'N/A'} • ${t.email ?? ''}",
                style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey[400] : Colors.grey[700]),
              ),
              trailing: IconButton(
                icon: const Icon(Iconsax.trash, color: Colors.redAccent),
                onPressed: () {},
              ),
            ),
          );
        },
      ),
    );
  }
}
