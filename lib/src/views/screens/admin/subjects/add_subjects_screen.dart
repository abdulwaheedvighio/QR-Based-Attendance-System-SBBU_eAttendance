import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_form_field_widget.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/subject_model.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/service/semester_services.dart';
import 'package:sbbu_e_attendance/src/service/subjects_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class SubjectsManagementScreen extends StatefulWidget {
  static const routeName = '/SubjectsManagementScreen';

  const SubjectsManagementScreen({super.key});

  @override
  State<SubjectsManagementScreen> createState() =>
      _SubjectsManagementScreenState();
}

class _SubjectsManagementScreenState extends State<SubjectsManagementScreen> {
  List<Subjects> _subjects = [];
  bool _isLoading = true;
  String? _error;

  String? selectedDepartmentId;
  String? selectedSemesterId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DepartmentServices>(context, listen: false)
          .fetchAllDepartments(context);
      Provider.of<SemesterService>(context, listen: false)
          .getAllSemesters(context);
      Provider.of<AuthService>(context, listen: false)
          .getAllTeachers(context);
      _fetchSubjects();
    });
  }

  Future<void> _fetchSubjects() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final subjectService = Provider.of<SubjectService>(context, listen: false);
      final result = await subjectService.getAllSubjects(context);
      setState(() {
        _subjects = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text("Manage Subjects"),
        backgroundColor: AppColors.primary,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSubjects,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildSubjectList(isDark),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddSubjectModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  // ===============================
  // 📋 SUBJECT LIST BUILDER
  // ===============================
  Widget _buildSubjectList(bool isDark) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Text(
          _error!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_subjects.isEmpty) {
      return const Center(child: Text("No subjects found"));
    }

    return ListView.builder(
      itemCount: _subjects.length,
      itemBuilder: (context, index) {
        final subject = _subjects[index]; // ✅ define subject here

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextWidget(
                text: subject.name ?? "Unknown Subject",
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color:
                isDark ? AppColors.darkTextPrimary : AppColors.lightText,
              ),
              const SizedBox(height: 6),
              CustomTextWidget(
                text: "Code: ${subject.code ?? "--"}",
                color: AppColors.primary,
                fontSize: 14,
              ),
              const SizedBox(height: 4),
              CustomTextWidget(
                text:
                "Department: ${subject.department?.name ?? "--"} | Semester: ${subject.semester?.name ?? "--"}",
                color: isDark ? Colors.white70 : Colors.black87,
                fontSize: 13,
              ),
              if (subject.description != null &&
                  subject.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: CustomTextWidget(
                    text: subject.description!,
                    fontSize: 13,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomTextWidget(
                    text:
                    "Teacher: ${subject.assignedTeacher?.teacherName ?? "Not Assigned"}",
                    fontSize: 13,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                  IconButton(
                    icon: const Icon(Icons.person_add_alt_1),
                    color: AppColors.primary,
                    tooltip: "Assign Teacher",
                    onPressed: () => _showAssignTeacherModal(context, subject.sId!),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================
  // 🟢 ADD SUBJECT MODAL
  // ==========================
  void _showAddSubjectModal(BuildContext context) {
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final deptService = Provider.of<DepartmentServices>(context);
        final semesterService = Provider.of<SemesterService>(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Add New Subject",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // 🟢 Subject Name
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: "Subject Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🟢 Subject Code
                  TextField(
                    controller: codeController,
                    decoration: InputDecoration(
                      labelText: "Subject Code",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🟢 Description
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: "Description (optional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  CustomTextFormFieldWidget(
                    hintText: "Select Department",
                    isDropdown: true,
                    value: selectedDepartmentId,
                    dropdownItems: deptService.departments.map((dept) {
                      return DropdownMenuItem(
                        value: dept.id,
                        child: Text(dept.name),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => selectedDepartmentId = value),
                    prefixIcon: Iconsax.building,
                  ),

                  CustomTextFormFieldWidget(
                    hintText: "Select Semester",
                    isDropdown: true,
                    value: selectedSemesterId,
                    dropdownItems: semesterService.semesters.map((sems) {
                      return DropdownMenuItem(
                        value: sems.sId,
                        child: Text(sems.name ?? ""),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => selectedSemesterId = value),
                    prefixIcon: Iconsax.book,
                  ),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () async {
                        final name = nameController.text.trim();
                        final code = codeController.text.trim();
                        final desc = descController.text.trim();
                        final sems = selectedSemesterId;
                        final dept = selectedDepartmentId;

                        if (name.isEmpty ||
                            code.isEmpty ||
                            sems == null ||
                            dept == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please fill all fields"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final subjectService =
                        Provider.of<SubjectService>(context, listen: false);

                        final response = await subjectService.addSubject(
                          context: context,
                          name: name,
                          code: code,
                          description: desc,
                          semester: sems,
                          department: dept,
                        );

                        if (response["success"]) {
                          if (mounted) Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(response["message"]),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _fetchSubjects();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(response["message"]),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        "Add Subject",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================
  // 👨‍🏫 ASSIGN TEACHER MODAL
  // ==========================
  void _showAssignTeacherModal(BuildContext context, String subjectId) async {
    final teacherService = Provider.of<AuthService>(context, listen: false);
    final subjectService = Provider.of<SubjectService>(context, listen: false);

    String? selectedTeacherId;

    if (teacherService.teacher.isEmpty) {
      await teacherService.getAllTeachers(context);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Assign Teacher",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: selectedTeacherId,
                  decoration: InputDecoration(
                    labelText: "Select Teacher",
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: teacherService.teacher.map((teach) {
                    return DropdownMenuItem<String>(
                      value: teach.sId,
                      child: Text(teach.teacherName ?? "Unknown"),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedTeacherId = value;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      if (selectedTeacherId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please select a teacher"),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      Navigator.pop(context);

                      final res = await subjectService.assignTeacher(
                        context: context,
                        subjectId: subjectId,
                        teacherId: selectedTeacherId!,
                      );

                      if (res["success"]) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(res["message"]),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _fetchSubjects();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(res["message"]),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text("Assign Teacher"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
