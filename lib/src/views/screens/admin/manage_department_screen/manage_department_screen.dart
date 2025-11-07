import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/department_model.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class ManageDepartmentScreen extends StatefulWidget {
  static const routeName = '/ManageDepartmentScreen';

  const ManageDepartmentScreen({super.key});

  @override
  State<ManageDepartmentScreen> createState() => _ManageDepartmentScreenState();
}

class _ManageDepartmentScreenState extends State<ManageDepartmentScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<DepartmentServices>(context, listen: false)
          .fetchAllDepartments(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final departmentProvider = Provider.of<DepartmentServices>(context);

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text("Manage Departments"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDepartmentModal(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => departmentProvider.fetchAllDepartments(context),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildDepartmentList(context, departmentProvider, isDark),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddDepartmentModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDepartmentList(BuildContext context,
      DepartmentServices departmentProvider, bool isDark) {
    if (departmentProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (departmentProvider.errorMessage != null) {
      return Center(
        child: Text(
          departmentProvider.errorMessage!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (departmentProvider.departments.isEmpty) {
      return const Center(child: Text("No departments found"));
    }

    return ListView.builder(
      itemCount: departmentProvider.departments.length,
      itemBuilder: (context, index) {
        final DepartmentModel dept = departmentProvider.departments[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextWidget(
                text: dept.name,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color:
                isDark ? AppColors.darkTextPrimary : AppColors.lightText,
              ),
              const SizedBox(height: 6),
              CustomTextWidget(
                text: "Code: ${dept.code}",
                color: AppColors.primary,
                fontSize: 14,
              ),
              if (dept.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: CustomTextWidget(
                    text: dept.description,
                    fontSize: 13,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  "Created by: ${dept.createdBy.adminName.isNotEmpty ? dept.createdBy.adminName : "Unknown"}",
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================
  // 🟢 Add Department Modal
  // ==========================
  void _showAddDepartmentModal(BuildContext context) {
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    final descController = TextEditingController();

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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Add New Department",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Department Name
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: "Department Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Department Code
                  TextField(
                    controller: codeController,
                    decoration: InputDecoration(
                      labelText: "Department Code",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Description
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

                  // Submit Button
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

                        if (name.isEmpty || code.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please fill all required fields."),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final departmentService =
                        Provider.of<DepartmentServices>(context,
                            listen: false);

                        final success = await departmentService.addDepartment(
                          context: context,
                          name: name,
                          code: code,
                          description: desc,
                        );

                        if (success) {
                          if (mounted) Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                              Text("Department added successfully!"),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                departmentService.errorMessage ??
                                    "Failed to add department.",
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        "Add Department",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
