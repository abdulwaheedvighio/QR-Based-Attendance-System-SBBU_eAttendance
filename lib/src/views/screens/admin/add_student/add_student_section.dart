import 'dart:io';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_elevated_button_widget.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_form_field_widget.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/service/semester_services.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class AddStudentSection extends StatefulWidget {
  const AddStudentSection({super.key});

  @override
  State<AddStudentSection> createState() => _AddStudentSectionState();
}

class _AddStudentSectionState extends State<AddStudentSection> {
  final _formKey = GlobalKey<FormState>();
  final studentNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final rollNumberController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  File? _image;
  bool _isLoading = false;
  String? _error;

  String? selectedDepartmentId;
  String? selectedSemester;
  String? selectedBatch;

  @override
  @override
  void initState() {
    super.initState();

    // Defer initial data load until after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // Fetch departments safely
      final deptService = Provider.of<DepartmentServices>(context, listen: false);
      await deptService.fetchAllDepartments(context);

      // Fetch semesters safely
      await _fetchSemesters();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = "Failed to load initial data: $e");
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchSemesters() async {
    try {
      final semesterService = Provider.of<SemesterService>(context, listen: false);
      await semesterService.getAllSemesters(context);

      if (!mounted) return;
      setState(() {
        _error = semesterService.errorMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = "Failed to fetch semesters: $e";
      });
    }
  }


  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked != null && mounted) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDepartmentId == null ||
        selectedSemester == null ||
        selectedBatch == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Please select Department, Semester, and Batch."),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.createStudentAccountByAdmin(
        context: context,
        studentName: studentNameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        rollNo: rollNumberController.text.trim(),
        department: selectedDepartmentId!,
        semester: selectedSemester!,
        phoneNumber: phoneController.text.trim(),
        address: addressController.text.trim(),
        profileImage: _image,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Student added successfully!")),
      );

      _formKey.currentState!.reset();
      setState(() {
        _image = null;
        selectedDepartmentId = null;
        selectedSemester = null;
        selectedBatch = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    studentNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    rollNumberController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deptService = Provider.of<DepartmentServices>(context);
    final semesterService = Provider.of<SemesterService>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // 🧑‍🎓 Profile Photo
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundColor:
                isDark ? AppColors.darkCard : Colors.grey[200],
                backgroundImage: _image != null ? FileImage(_image!) : null,
                child: _image == null ? const Icon(Iconsax.camera, size: 30) : null,
              ),
            ),
            const SizedBox(height: 20),

            CustomTextFormFieldWidget(
                controller: studentNameController,
                hintText: "Student Name",
                prefixIcon: Iconsax.user),
            const SizedBox(height: 10),
            CustomTextFormFieldWidget(
                controller: emailController,
                hintText: "Email Address",
                prefixIcon: Iconsax.sms),
            const SizedBox(height: 10),
            CustomTextFormFieldWidget(
                controller: passwordController,
                hintText: "Password",
                obscureText: true,
                prefixIcon: Iconsax.lock),
            const SizedBox(height: 10),
            CustomTextFormFieldWidget(
                controller: rollNumberController,
                hintText: "Roll Number",
                prefixIcon: Iconsax.hashtag),
            const SizedBox(height: 10),

            // 🔽 Department Dropdown
            CustomTextFormFieldWidget(
              hintText: "Select Department",
              isDropdown: true,
              value: selectedDepartmentId,
              dropdownItems: (deptService.departments ?? []).map((dept) {
                return DropdownMenuItem(
                  value: dept.id,
                  child: Text(dept.name),
                );
              }).toList(),
              onChanged: (value) => setState(() => selectedDepartmentId = value),
              prefixIcon: Iconsax.building,
            ),
            const SizedBox(height: 10),

            // 🔽 Semester Dropdown
            CustomTextFormFieldWidget(
              hintText: "Select Semester",
              isDropdown: true,
              value: selectedSemester,
              dropdownItems: (semesterService.semesters ?? []).map((sem) {
                return DropdownMenuItem(
                  value: sem.sId,
                  child: Text(sem.name ?? ""),
                );
              }).toList(),
              onChanged: (value) => setState(() => selectedSemester = value),
              prefixIcon: Iconsax.book,
            ),
            const SizedBox(height: 10),

            // 🔽 Batch Dropdown
            CustomTextFormFieldWidget(
              hintText: "Select Batch",
              isDropdown: true,
              value: selectedBatch,
              dropdownItems: const [
                DropdownMenuItem(value: "22", child: Text("22")),
                DropdownMenuItem(value: "23", child: Text("23")),
                DropdownMenuItem(value: "24", child: Text("24")),
                DropdownMenuItem(value: "25", child: Text("25")),
              ],
              onChanged: (value) => setState(() => selectedBatch = value),
              prefixIcon: Iconsax.calendar_1,
            ),
            const SizedBox(height: 10),

            CustomTextFormFieldWidget(
                controller: phoneController,
                hintText: "Phone Number",
                prefixIcon: Iconsax.call),
            const SizedBox(height: 10),
            CustomTextFormFieldWidget(
                controller: addressController,
                hintText: "Address",
                prefixIcon: Iconsax.location),
            const SizedBox(height: 20),

            CustomElevatedButtonWidget(
              text: "Add Student",
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _submit,
              borderRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}
