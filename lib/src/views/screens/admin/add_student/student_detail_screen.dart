import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sbbu_e_attendance/src/model/students_model.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class StudentDetailScreen extends StatelessWidget {
  final Students student;
  const StudentDetailScreen({super.key, required this.student});

  String _safe(dynamic v, [String fallback = 'N/A']) {
    if (v == null) return fallback;
    if (v is String && v.isEmpty) return fallback;
    return v.toString();
  }

  String _getDepartmentName() {
    final dep = student.department;
    if (dep == null) return 'N/A';
    try {
      if (dep is String) return dep; // id
      return (dep as dynamic).name ?? dep.toString();
    } catch (e) {
      return dep.toString();
    }
  }

  String _getSemesterName() {
    final sem = student.semester;
    if (sem == null) return 'N/A';
    try {
      if (sem is String) return sem;
      return (sem as dynamic).name ?? (sem as dynamic).number?.toString() ?? sem.toString();
    } catch (e) {
      return sem.toString();
    }
  }

  Widget _infoRow(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: isDark ? Colors.white70 : Colors.black54),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : Colors.black54)),
                const SizedBox(height: 3),
                Text(value,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(student.studentName ?? 'Student Detail'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            CircleAvatar(
              radius: 56,
              backgroundImage: (student.profileImage != null && student.profileImage!.isNotEmpty)
                  ? NetworkImage(student.profileImage!) as ImageProvider
                  : const AssetImage("assets/images/default_user.png"),
              backgroundColor: isDark ? AppColors.darkCard : Colors.grey[200],
            ),
            const SizedBox(height: 12),
            Text(student.studentName ?? 'N/A',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87)),
            const SizedBox(height: 8),
            Text(student.email ?? 'N/A',
                style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
            const SizedBox(height: 18),

            Card(
              color: isDark ? AppColors.darkCard : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  children: [
                    _infoRow(Iconsax.hashtag, "Roll Number", _safe(student.rollNumber), isDark),
                    _infoRow(Iconsax.building, "Department", _getDepartmentName(), isDark),
                    _infoRow(Iconsax.book, "Semester", _safe(student.semester), isDark),
                    _infoRow(Iconsax.call, "Phone", _safe(student.phoneNumber), isDark),
                    _infoRow(Iconsax.location, "Address", _safe(student.address), isDark),
                    _infoRow(Iconsax.calendar, "Created At", _safe(student.createdAt), isDark),
                    // add more rows as needed
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // action buttons (example)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: open edit student screen
                    },
                    icon: const Icon(Iconsax.edit_2),
                    label: const Text("Edit"),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: delete or other action
                    },
                    icon: const Icon(Iconsax.trash),
                    label: const Text("Delete"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
