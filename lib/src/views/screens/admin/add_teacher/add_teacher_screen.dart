import 'dart:io';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_form_field_widget.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/utils/helper/device_helper.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_elevated_button_widget.dart';

class AddTeacherScreen extends StatefulWidget {
  const AddTeacherScreen({super.key});

  @override
  State<AddTeacherScreen> createState() => _AddTeacherScreenState();
}

class _AddTeacherScreenState extends State<AddTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  final teacherNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final facultyController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final qualificationController = TextEditingController();
  final subjectsController = TextEditingController();

  File? _image;
  bool _isLoading = false;
  String? selectedDepartmentId; // 🔹 For storing selected department ID

  @override
  void initState() {
    super.initState();
    // Fetch departments when screen loads
    Future.microtask(() {
      Provider.of<DepartmentServices>(context, listen: false)
          .fetchAllDepartments(context);
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _addTeacher() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedDepartmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please select a department")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final auth = Provider.of<AuthService>(context, listen: false);
    try {
      await auth.createTeacherAccountByAdmin(
        context: context,
        teacherName: teacherNameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        facultyMember: facultyController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        address: addressController.text.trim(),
        qualification: qualificationController.text.trim(),
        subjects: subjectsController.text.trim(),
        profileImage: _image,
        // 🔹 Add selected department ID in backend call later
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Teacher Added Successfully!")),
      );
      _formKey.currentState!.reset();
      setState(() {
        _image = null;
        selectedDepartmentId = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final deptService = Provider.of<DepartmentServices>(context);

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // 🧑‍🏫 Profile Image
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor:
                    isDark ? AppColors.darkCard : Colors.grey[200],
                    backgroundImage:
                    _image != null ? FileImage(_image!) : null,
                    child: _image == null
                        ? Icon(Iconsax.camera, color: AppColors.primary, size: 30)
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Upload Profile Photo",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 25),

                // 🧾 Remaining Text Fields
                CustomTextFormFieldWidget(
                    controller: teacherNameController,
                    hintText: "Full Name",
                    prefixIcon: Iconsax.user),
                const SizedBox(height: 12),
                CustomTextFormFieldWidget(
                    controller: emailController,
                    hintText: "Email Address",
                    prefixIcon: Iconsax.sms),
                const SizedBox(height: 12),
                CustomTextFormFieldWidget(
                    controller: passwordController,
                    hintText: "Password",
                    prefixIcon: Iconsax.lock,
                    obscureText: true),
                const SizedBox(height: 12),
                CustomTextFormFieldWidget(
                    controller: qualificationController,
                    hintText: "Qualification (e.g. MS, PhD)",
                    prefixIcon: Iconsax.book),
                const SizedBox(height: 12),
                CustomTextFormFieldWidget(
                    controller: subjectsController,
                    hintText: "Subjects (comma separated)",
                    prefixIcon: Iconsax.teacher),
                const SizedBox(height: 12),
                CustomTextFormFieldWidget(
                    controller: phoneController,
                    hintText: "Phone Number",
                    prefixIcon: Iconsax.call),
                const SizedBox(height: 12),
                CustomTextFormFieldWidget(
                    controller: addressController,
                    hintText: "Address",
                    prefixIcon: Iconsax.location),
                const SizedBox(height: 12),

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
                          fontFamily: "Poppins",
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedDepartmentId = value);
                  },
                  prefixIcon: Icons.school_outlined,
                ),

                const SizedBox(height: 30),

                // 🚀 Submit Button
                CustomElevatedButtonWidget(
                  text: deptService.isLoading
                      ? "Loading Departments..."
                      : "Add Teacher",
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _addTeacher,
                  borderRadius: 10,
                ),
                SizedBox(
                    height: UDeviceHelper.getBottomNavigationBarHeight() + 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
