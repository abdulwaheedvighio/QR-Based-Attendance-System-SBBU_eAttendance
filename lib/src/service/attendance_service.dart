import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/config/api_config.dart';
import 'package:sbbu_e_attendance/src/model/admin_attendance_model.dart';
import 'package:sbbu_e_attendance/src/model/attendance_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';

class AttendanceService extends ChangeNotifier {
  final String baseUrl = ApiConfig.baseUrl;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ✅ Generate QR Attendance (Teacher)
  Future<Map<String, dynamic>?> generateQrAttendance({
    required BuildContext context,
    required String title,
    required String subjectId,
    required double latitude,
    required double longitude,
    required double radiusMeters,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final token = Provider.of<UserDetailProvider>(context, listen: false).token;
      if (token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("⚠️ Please log in first")),
        );
        return null;
      }

      final url = Uri.parse('$baseUrl/generate');
      final body = {
        "title": title,
        "subjectId": subjectId,
        "durationMinutes": 10,
        "teacherLatitude": latitude,
        "teacherLongitude": longitude,
        "radiusMeters": radiusMeters,
      };

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body), // ✅ Important: convert Map to JSON string
      );

      final responseData = jsonDecode(response.body);
      debugPrint("📡 QR Generate Response: $responseData");

      if (response.statusCode == 201 && responseData["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData["message"])),
        );
        return responseData;
      } else {
        throw Exception(responseData["message"]);
      }
    } catch (error) {
      debugPrint("❌ QR Generate Error: $error");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$error")));
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Scan QR Code (Student)
  Future<Map<String, dynamic>?> scanQrAttendance({
    required BuildContext context,
    required String tokenValue,
    required double latitude,
    required double longitude,
    required String deviceId,
    String? selfieImageUrl,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final token = Provider.of<UserDetailProvider>(context, listen: false).token;
      if (token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("⚠️ Please log in first")),
        );
        return null;
      }

      final url = Uri.parse('$baseUrl/scan');
      final body = jsonEncode({
        "token": tokenValue,
        "latitude": latitude,
        "longitude": longitude,
        "deviceId": deviceId,
        if (selfieImageUrl != null) "selfieImageUrl": selfieImageUrl,
      });

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );

      final responseData = jsonDecode(response.body);
      debugPrint("📡 QR Scan Response: $responseData");

      if (response.statusCode == 200 && responseData["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData["message"])),
        );
        return responseData;
      } else {
        throw Exception(responseData["message"]);
      }
    } catch (error) {
      debugPrint("❌ QR Scan Error: $error");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$error")));
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Get Attendance (Student/Teacher)
  Future<List<AttendanceModel>> getAttendance({
    required BuildContext context,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final token = Provider.of<UserDetailProvider>(context, listen: false).token;
      if (token.isEmpty) return [];

      final response = await http.get(
        Uri.parse('$baseUrl/get-all-attendance'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final jsonData = jsonDecode(response.body);
      debugPrint("📡 Attendance List Response: $jsonData");

      if (response.statusCode == 200 && jsonData["success"] == true) {
        return (jsonData["data"] as List)
            .map((e) => AttendanceModel.fromJson(e))
            .toList();
      } else {
        throw Exception(jsonData["message"]);
      }
    } catch (error) {
      debugPrint("❌ Attendance Fetch Error: $error");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$error")));
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Get Attendance Summary (Present + Absent)
  Future<List<AttendanceModel>> getAttendanceSummary({
    required BuildContext context,
    required String qrId,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final token = Provider.of<UserDetailProvider>(context, listen: false).token;
      if (token.isEmpty) return [];

      final response = await http.get(
        Uri.parse('$baseUrl/attendance-summary/$qrId'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final jsonData = jsonDecode(response.body);
      debugPrint("📡 Attendance Summary Response: $jsonData");

      if (response.statusCode == 200 && jsonData["success"] == true) {
        final List<dynamic> list = jsonData["attendanceList"];
        return list.map((e) => AttendanceModel.fromJson(e)).toList();
      } else {
        throw Exception(jsonData["message"]);
      }
    } catch (error) {
      debugPrint("❌ Attendance Summary Error: $error");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$error")));
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Get Admin Attendance Report (All Students)
  Future<List<AdminAttendanceModel>> getAdminAttendanceReport({
    required BuildContext context,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final token = Provider.of<UserDetailProvider>(context, listen: false).token;
      if (token.isEmpty) return [];

      final response = await http.get(
        Uri.parse('$baseUrl/admin-report'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final jsonData = jsonDecode(response.body);
      debugPrint("📡 Admin Attendance Report: $jsonData");

      if (response.statusCode == 200 && jsonData["success"] == true) {
        final List<dynamic> list = jsonData["data"];
        return list.map((e) => AdminAttendanceModel.fromJson(e)).toList();
      } else {
        throw Exception(jsonData["message"]);
      }
    } catch (error) {
      debugPrint("❌ Admin Attendance Fetch Error: $error");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$error")));
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
