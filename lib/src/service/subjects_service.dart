import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/config/api_config.dart';
import 'package:sbbu_e_attendance/src/model/subject_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';

class SubjectService with ChangeNotifier {
  final String baseUrl = ApiConfig.baseUrl;
  bool _isLoading = false;
  bool get isLoading => _isLoading;


  // Helper for showing SnackBars
  void _showMessage(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// 📘 Add New Subject (Admin)
  Future<Map<String, dynamic>> addSubject({
    required BuildContext context,
    required String name,
    required String code,
    required String department,
    required String semester,
    String? description,
  }) async {
    try {
      final token =
          Provider.of<UserDetailProvider>(context, listen: false).token;

      final response = await http.post(
        Uri.parse("$baseUrl/admin/subjects/add-subject"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "name": name,
          "code": code,
          "department": department,
          "semester": semester,
          "description": description ?? "",
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data["success"] == true) {
        return {"success": true, "message": data["message"] ?? "Subject added"};
      } else {
        return {"success": false, "message": data["message"] ?? "Failed"};
      }
    } catch (e) {
      debugPrint("❌ Error adding subject: $e");
      return {"success": false, "message": "Something went wrong"};
    }
  }

  /// 📋 Get All Subjects (Admin)
  Future<List<Subjects>> getAllSubjects(BuildContext context) async {
    List<Subjects> subjectList = [];
    try {
      final token =
          Provider.of<UserDetailProvider>(context, listen: false).token;

      final response = await http.get(
        Uri.parse("$baseUrl/admin/subjects/get-allSubjects"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        SubjectModel subjectModel = SubjectModel.fromJson(data);
        subjectList = subjectModel.subjects ?? [];
      } else {
        debugPrint("⚠️ Failed to fetch subjects: ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Error fetching subjects: $e");
    }
    return subjectList;
  }

  /// 👨‍🏫 Assign Teacher to Subject (Admin)
  Future<Map<String, dynamic>> assignTeacher({
    required BuildContext context,
    required String subjectId,
    required String teacherId,
  }) async {
    try {
      final token =
          Provider.of<UserDetailProvider>(context, listen: false).token;

      final response = await http.put(
        Uri.parse("$baseUrl/admin/subjects/assign-teacher"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "subjectId": subjectId,
          "teacherId": teacherId,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["success"] == true) {
        return {"success": true, "message": data["message"] ?? "Teacher assigned"};
      } else {
        return {"success": false, "message": data["message"] ?? "Failed to assign"};
      }
    } catch (e) {
      debugPrint("❌ Error assigning teacher: $e");
      return {"success": false, "message": "Something went wrong"};
    }
  }

  /// ✅ Get Assigned Subjects (Teacher)
  Future<List<Subjects>> getAssignedSubjects(BuildContext context) async {
    List<Subjects> assignedSubjects = [];

    try {
      _isLoading = true;
      notifyListeners();

      final token =
          Provider.of<UserDetailProvider>(context, listen: false).token;

      if (token.isEmpty) {
        _showMessage(context, "⚠️ You are not logged in");
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/admin/subjects/get-assigned-subjects'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("📡 Status Code: ${response.statusCode}");
      print("📡 Response Body: ${response.body}");

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        final List<dynamic> data = responseData["subjects"];
        assignedSubjects = data.map((e) => Subjects.fromJson(e)).toList();
      } else {
        _showMessage(
          context,
          responseData["message"] ?? "❌ Failed to fetch assigned subjects",
        );
      }

    } catch (e) {
      debugPrint("❌ Get Assigned Subjects Error: $e");
      _showMessage(context, "Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return assignedSubjects;
  }
}
