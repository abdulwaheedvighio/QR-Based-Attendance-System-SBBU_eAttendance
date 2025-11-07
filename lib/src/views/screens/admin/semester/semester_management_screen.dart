import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_form_field_widget.dart';
import 'package:sbbu_e_attendance/src/model/semester_model.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/service/semester_services.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class SemesterManagementScreen extends StatefulWidget {
  static const routeName = '/SemesterManagementScreen';
  const SemesterManagementScreen({super.key});

  @override
  State<SemesterManagementScreen> createState() =>
      _SemesterManagementScreenState();
}

class _SemesterManagementScreenState extends State<SemesterManagementScreen> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DepartmentServices>(context, listen: false)
          .fetchAllDepartments(context);
      _fetchSemesters();
    });

  }

  Future<void> _fetchSemesters() async {
    final semesterService = Provider.of<SemesterService>(context, listen: false);
    await semesterService.getAllSemesters(context);
    setState(() {
      _isLoading = false;
      _error = semesterService.errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final semesterService = Provider.of<SemesterService>(context);

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text("Manage Semesters"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddSemesterModal(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSemesters,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildSemesterList(isDark, semesterService),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddSemesterModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  // ===========================
  // 📋 SEMESTER LIST VIEW
  // ===========================
  Widget _buildSemesterList(bool isDark, SemesterService semesterService) {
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

    if (semesterService.semesters.isEmpty) {
      return const Center(child: Text("No semesters found"));
    }

    return ListView.builder(
      itemCount: semesterService.semesters.length,
      itemBuilder: (context, index) {
        final Semesters sem = semesterService.semesters[index];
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextWidget(
                      text: sem.name ?? "Unknown",
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color:
                      isDark ? AppColors.darkTextPrimary : AppColors.lightText,
                    ),
                    const SizedBox(height: 6),
                    CustomTextWidget(
                      text:
                      "Department: ${sem.department?.name ?? '--'}\nSemester No: ${sem.number ?? '--'}",
                      color: isDark ? Colors.white70 : Colors.black87,
                      fontSize: 13,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Iconsax.trash),
                color: Colors.redAccent,
                tooltip: "Delete Semester",
                onPressed: () => _confirmDeleteSemester(context, sem.sId ?? ""),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================
  // 🔴 CONFIRM DELETE DIALOG
  // ===========================
  Future<void> _confirmDeleteSemester(BuildContext context, String semesterId) async {
    final semesterService = Provider.of<SemesterService>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Semester?"),
        content:
        const Text("Are you sure you want to delete this semester?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await semesterService.deleteSemester(
        context: context,
        semesterId: semesterId,
      );
      _fetchSemesters();
    }
  }

  // ===========================
  // 🟢 ADD SEMESTER MODAL
  // ===========================
  void _showAddSemesterModal(BuildContext context) {
    final nameController = TextEditingController();
    final numberController = TextEditingController();
    final deptService = Provider.of<DepartmentServices>(context, listen: false);
    String? selectedDepartmentId;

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
          child: StatefulBuilder(
            builder: (ctx, setModalState) => Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBackground : Colors.white,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Add New Semester",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),

                    // Semester Name
                    CustomTextFormFieldWidget(
                      controller: nameController,
                      hintText: "Semester Name (e.g. 1st Semester)",
                    ),
                    const SizedBox(height: 12),

                    // Semester Number
                    CustomTextFormFieldWidget(
                      controller: numberController,
                      hintText: "Semester Number (e.g. 1, 2, 3...)",
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Department Dropdown
                    CustomTextFormFieldWidget(
                      hintText: "Select Department",
                      isDropdown: true,
                      value: selectedDepartmentId,
                      dropdownItems: deptService.departments.map((dept) {
                        return DropdownMenuItem(
                          value: dept.id,
                          child: Text(
                            dept.name,
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setModalState(() => selectedDepartmentId = value),
                      prefixIcon: Iconsax.building,
                    ),

                    const SizedBox(height: 20),

                    // Add Button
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
                          final number = numberController.text.trim();

                          if (name.isEmpty ||
                              number.isEmpty ||
                              selectedDepartmentId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please fill all required fields."),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final semesterService =
                          Provider.of<SemesterService>(context, listen: false);

                          final success = await semesterService.addSemester(
                            context: context,
                            name: name,
                            number: number,
                            department: selectedDepartmentId!,
                          );

                          if (success && mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Semester added successfully ✅"),
                                backgroundColor: Colors.green,
                              ),
                            );
                            _fetchSemesters();
                          }
                        },
                        child: const Text(
                          "Add Semester",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
