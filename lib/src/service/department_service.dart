import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/config/api_config.dart';
import 'package:sbbu_e_attendance/src/model/department_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';

class DepartmentServices extends ChangeNotifier {
  List<DepartmentModel> _departments = [];
  bool _isLoading = false;
  String? _errorMessage;
  final String baseUrl = ApiConfig.baseUrl;

  List<DepartmentModel> get departments => _departments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ============================
  // 🟢 Add Department
  // ============================
  Future<bool> addDepartment({
    required BuildContext context,
    required String name,
    required String code,
    String description = "",
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;

      if (token.isEmpty) {
        _errorMessage = "No token found. Please login again.";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final url = Uri.parse("$baseUrl/admin/add-department");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "name": name,
          "code": code,
          "description": description,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data["success"] == true) {
        // Add to local list
        final newDepartment = DepartmentModel.fromJson(data["department"]);
        _departments.insert(0, newDepartment);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data["message"] ?? "Failed to add department";
      }
    } catch (error) {
      _errorMessage = "Error: ${error.toString()}";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // ============================
  // 🔵 Fetch All Departments
  // ============================
  Future<void> fetchAllDepartments(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;

      final url = Uri.parse("$baseUrl/admin/departments");
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        _departments = (data["departments"] as List)
            .map((e) => DepartmentModel.fromJson(e))
            .toList();
        _errorMessage = null;
      } else {
        _errorMessage = data["message"] ?? "Failed to fetch departments";
      }
    } catch (error) {
      _errorMessage = "Error fetching departments: ${error.toString()}";
    }

    _isLoading = false;
    notifyListeners();
  }
}
