import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/config/api_config.dart';
import 'package:sbbu_e_attendance/src/model/announcement_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';

class AnnouncementService extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<AnnouncementModel> _announcements = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<AnnouncementModel> get announcements => _announcements;

  final String baseUrl = ApiConfig.baseUrl;

  // ===================================================================
  // 🔥 CREATE ANNOUNCEMENT (ADMIN)
  // ===================================================================
  Future<bool> createAnnouncement({
    required BuildContext context,
    required String title,
    required String message,
    required String targetType,
    List<String>? targetTeacherIds,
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

      // 🟢 SAFEST conversion → always array
      final List<String> safeTeacherIds =
      targetTeacherIds != null ? List<String>.from(targetTeacherIds) : [];

      final url = Uri.parse("$baseUrl/announcement/send-announcement");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "title": title,
          "message": message,
          "targetType": targetType,
          "targetTeacherIds": safeTeacherIds,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data["success"] == true) {
        final newAnnouncement = AnnouncementModel.fromJson(data["data"]);
        _announcements.insert(0, newAnnouncement);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data["message"] ?? "Failed to create announcement.";
      }
    } catch (e) {
      _errorMessage = "Error: ${e.toString()}";
      print("Error Creating Announcement: $e");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // ===================================================================
  // 🔥 FETCH ANNOUNCEMENTS
  // ===================================================================
  Future<void> fetchAnnouncements(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
      final token = userProvider.token;
      final role = userProvider.user!.role.toLowerCase();
      final userId = userProvider.user!.id;

      if (token.isEmpty) {
        _errorMessage = "No token found. Please login again.";
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Choose endpoint based on role
      String endpoint = "/announcement/student-announcements";
      if (role == "teacher" || role == "admin") {
        endpoint = "/announcement/teacher-announcements";
      }

      final url = Uri.parse("$baseUrl$endpoint");

      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        List<AnnouncementModel> fetched = (data["data"] as List)
            .map((e) => AnnouncementModel.fromJson(e))
            .toList();

        // 🔹 Filter teacher-specific announcements locally
        if (role == "teacher") {
          fetched = fetched.where((ann) {
            return ann.targetType == "All" ||
                (ann.targetType == "Teacher" &&
                    ann.targetTeacherIds.contains(userId));
          }).toList();
        }

        _announcements = fetched;
      } else {
        _errorMessage = data["message"] ?? "Failed to fetch announcements.";
      }
    } catch (e) {
      _errorMessage = "Error: ${e.toString()}";
      print("Fetch Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }
}
