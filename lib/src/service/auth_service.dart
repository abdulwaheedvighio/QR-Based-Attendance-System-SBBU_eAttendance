import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/config/api_config.dart';
import 'package:sbbu_e_attendance/src/model/students_model.dart';
import 'package:sbbu_e_attendance/src/model/user_model.dart';
import 'package:sbbu_e_attendance/src/model/teacher_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/admin_root_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_root_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_root_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';


class AuthService extends ChangeNotifier {
  final String baseUrl = ApiConfig.baseUrl;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Teachers> teacher = [];

  // ===================================================
  // ✅ Create Teacher Account (Admin)
  // ===================================================
  Future<void> createTeacherAccountByAdmin({
    required BuildContext context,
    required String teacherName,
    required String email,
    required String password,
    required String facultyMember,
    required String phoneNumber,
    required String address,
    required String qualification,
    required String subjects,
    File? profileImage,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final url = Uri.parse("$baseUrl/admin/add-teacher");
      final userDetailProvider =
      Provider.of<UserDetailProvider>(context, listen: false);
      final token = userDetailProvider.token;

      if (token == null || token.isEmpty) {
        _showError(context, "Unauthorized: Missing or invalid token");
        return;
      }

      var request = http.MultipartRequest("POST", url);
      request.headers['Authorization'] = 'Bearer $token';
      request.fields.addAll({
        "teacherName": teacherName,
        "email": email,
        "password": password,
        "facultyMember": facultyMember,
        "phoneNumber": phoneNumber,
        "address": address,
        "qualification": qualification,
        "subjects": subjects,
      });

      if (profileImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          "profileImage",
          profileImage.path,
        ));
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final data = jsonDecode(responseBody);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "✅ Teacher added successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showError(context, data["message"] ?? "❌ Failed to add teacher");
      }
    } catch (error) {
      _showError(context, "Error: $error");
      debugPrint("❌ Create Teacher Error: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===================================================
  // ✅ Create Student Account (Admin)
  // ===================================================
  Future<void> createStudentAccountByAdmin({
    required BuildContext context,
    required String studentName,
    required String email,
    required String password,
    required String rollNo,
    required String department,
    required String semester,
    required String phoneNumber,
    required String address,
    File? profileImage,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final url = Uri.parse("$baseUrl/admin/add-student");
      final userDetailProvider =
      Provider.of<UserDetailProvider>(context, listen: false);
      final token = userDetailProvider.token;

      if (token == null || token.isEmpty) {
        _showError(context, "Unauthorized: Missing token");
        return;
      }

      var request = http.MultipartRequest("POST", url);
      request.headers.addAll({
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      });

      request.fields.addAll({
        "studentName": studentName,
        "email": email,
        "password": password,
        "rollNumber": rollNo,
        "department": department,
        "semester": semester,
        "phoneNumber": phoneNumber,
        "address": address,
      });

      if (profileImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath("profileImage", profileImage.path),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(responseBody);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "✅ Student added successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final data = jsonDecode(responseBody);
        _showError(context, data["message"] ?? "❌ Failed to add student");
      }
    } catch (error) {
      _showError(context, "Error: $error");
      debugPrint("❌ Create Student Error: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===================================================
  // ✅ Get All Teachers (Admin)
  // ===================================================
  Future<TeacherModel?> getAllTeachers(BuildContext context) async {
    try {
      final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;

      if (token == null || token.isEmpty) {
        _showError(context, "Unauthorized: Missing token");
        return null;
      }

      final response = await http.get(
        Uri.parse("$baseUrl/admin/get-all-teachers"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final teacherModel = TeacherModel.fromJson(data);

        // Store in your local list if you want to reuse later
        teacher = teacherModel.teachers ?? [];
        notifyListeners();

        return teacherModel; // ✅ return the model for your screen
      } else {
        _showError(context, "❌ Failed to fetch teachers");
        return null;
      }
    } catch (e) {
      _showError(context, "Error fetching teachers: $e");
      return null;
    }
  }

  // ===================================================
  // ✅ Get All Students (Admin)
  // ===================================================
  Future<StudentModel?> getAllStudents(BuildContext context) async {
    try {
      final userProvider =
      Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;

      if (token == null || token.isEmpty) {
        _showError(context, "Unauthorized: Missing token");
        return null;
      }

      final response = await http.get(
        Uri.parse("$baseUrl/admin/get-all-students"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return StudentModel.fromJson(data);
      } else {
        _showError(context, "❌ Failed to fetch students");
        return null;
      }
    } catch (e) {
      _showError(context, "Error fetching students: $e");
      return null;
    }
  }

  // ===================================================
  // ✅ User Login
  // ===================================================
  Future<void> userLogin(
      BuildContext context,
      String email,
      String password,
      ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["success"] == true) {
        final newUser = UserModel.fromJson(data["user"]);
        final newToken = data["token"];

        final userProvider =
        Provider.of<UserDetailProvider>(context, listen: false);
        await userProvider.saveUserData(newToken, newUser);

        if (newUser.role == "admin") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminRootScreen()),
          );
        } else if (newUser.role == "teacher") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const TeacherRootScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const StudentRootScreen()),
          );
        }
      } else {
        _showError(context, data["message"] ?? "Login failed");
      }
    } catch (e) {
      _showError(context, "Something went wrong: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===================================================
  // ✅ Error Snackbar
  // ===================================================
  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
