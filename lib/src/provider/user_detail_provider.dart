import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sbbu_e_attendance/src/model/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserDetailProvider extends ChangeNotifier {
  String _token = '';
  UserModel? _user;
  String _userId = '';

  // Getters
  String get token => _token;
  UserModel? get user => _user;
  String get userId => _userId;
  bool get isLoggedIn => _token.isNotEmpty && _user != null;

  /// ✅ Save user data (token + user info)
  Future<void> saveUserData(String newToken, UserModel newUser) async {
    final prefs = await SharedPreferences.getInstance();

    _token = newToken;
    _user = newUser;
    _userId = newUser.id ?? "";

    await prefs.setString("token", _token);
    await prefs.setString("userId", _userId);
    await prefs.setString(
      "user",
      jsonEncode({
        "id": newUser.id,
        "name": newUser.name,
        "email": newUser.email,
        "role": newUser.role,
        "rollNumber": newUser.rollNumber,
        "department": newUser.department,
        "semester": newUser.semester,
        "qualification": newUser.qualification,
        "experience": newUser.experience,
        "subjects": newUser.subjects,
        "phoneNumber": newUser.phoneNumber,
        "address": newUser.address,
        "profileImage": newUser.profileImage,
      }),
    );

    print("✅ User & Token saved");
    print("ID: ${newUser.id}");
    print("Role: ${newUser.role}");
    print("Name: ${newUser.name}");
    print("Email: ${newUser.email}");

    notifyListeners(); // ✅ Notify Provider listeners
  }

  /// ✅ Load user data from SharedPreferences
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    _token = prefs.getString("token") ?? "";
    _userId = prefs.getString("userId") ?? "";

    final userJson = prefs.getString("user");
    if (userJson != null && userJson.isNotEmpty) {
      _user = UserModel.fromJson(jsonDecode(userJson));
    }

    print("✅ User loaded: ${_user?.name}, ID: $_userId, Token: $_token");
    notifyListeners();
  }

  /// ✅ Clear user data (Logout)
  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _token = '';
    _userId = '';
    _user = null;

    print("✅ User data cleared (Logout)");
    notifyListeners();
  }
}
