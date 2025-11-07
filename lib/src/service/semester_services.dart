import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/config/api_config.dart';
import 'package:sbbu_e_attendance/src/model/semester_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';

class SemesterService with ChangeNotifier {
  final String baseUrl = "${ApiConfig.baseUrl}";
  bool isLoading = false;
  String? errorMessage;
  List<Semesters> semesters = [];

  /// ✅ Add new semester (Admin only)
  Future<bool> addSemester({
    required BuildContext context,
    required String name,
    required String number,
    required String department,
  }) async {
    try {
      final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;

      final response = await http.post(
        Uri.parse('$baseUrl/admin/add-semester'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'number': number,
          'department': department,
        }),
      );

      if (response.statusCode == 201) {
        await getAllSemesters(context);
        return true;
      } else {
        final data = jsonDecode(response.body);
        errorMessage = data['message'] ?? 'Failed to add semester.';
        debugPrint("❌ addSemester Error: $errorMessage");
        return false;
      }
    } catch (e) {
      errorMessage = e.toString();
      debugPrint("❌ addSemester Exception: $errorMessage");
      return false;
    }
  }


  /// ✅ Get all semesters (filtered unique names)
  Future<void> getAllSemesters(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();

      final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;

      final response = await http.get(
        Uri.parse('$baseUrl/admin/get-all-semester'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        SemesterModel model = SemesterModel.fromJson(data);

        // ✅ remove duplicates by semester name
        final seen = <String>{};
        semesters = (model.semesters ?? [])
            .where((s) => seen.add(s.name ?? ''))
            .toList();

        errorMessage = null;
      } else {
        final data = jsonDecode(response.body);
        errorMessage = data['message'] ?? 'Failed to fetch semesters.';
      }
    } catch (e) {
      errorMessage = e.toString();
      debugPrint("❌ getAllSemesters Error: $errorMessage");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ Delete semester (Admin only)
  Future<bool> deleteSemester({
    required BuildContext context,
    required String semesterId,
  }) async {
    try {
      final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;

      final response = await http.delete(
        Uri.parse('$baseUrl/admin/delete-semester/$semesterId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        semesters.removeWhere((sem) => sem.sId == semesterId);
        notifyListeners();

        // ✅ Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Semester deleted successfully ✅'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        return true;
      } else {
        final data = jsonDecode(response.body);
        errorMessage = data['message'] ?? 'Failed to delete semester.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage!),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        return false;
      }
    } catch (e) {
      errorMessage = e.toString();
      debugPrint("❌ deleteSemester Error: $errorMessage");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $errorMessage"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return false;
    }
  }
}
