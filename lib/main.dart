import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/service/announcement_service.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/chat_screens/teacher_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Services & Providers
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/service/semester_services.dart';
import 'package:sbbu_e_attendance/src/service/subjects_service.dart';
import 'package:sbbu_e_attendance/src/service/chat_services.dart';

// Screens
import 'package:sbbu_e_attendance/src/views/splash_screen/splash_screen.dart';
import 'package:sbbu_e_attendance/src/views/onboarding_screen/onboarding_screen.dart';
import 'package:sbbu_e_attendance/src/views/auth_screens/login_screen/login_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_student/student_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_teacher/teacher_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/manage_department_screen/manage_department_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/semester/semester_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/subjects/add_subjects_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/admin_announcement_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_root_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/qr_code_scanner_screen/qr_code_scanner_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_attendance_history/student_attendance_history_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_root_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/qr_code_generate/teacher_qr_code_generate_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/chat/student_list_screen/student_list_screen.dart';

// Theme
import 'package:sbbu_e_attendance/src/utils/theme/theme.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserDetailProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => AttendanceService()),
        ChangeNotifierProvider(create: (_) => DepartmentServices()),
        ChangeNotifierProvider(create: (_) => SubjectService()),
        ChangeNotifierProvider(create: (_) => SemesterService()),
        ChangeNotifierProvider(create: (_) => ChatService()),
        ChangeNotifierProvider(create: (context)=> AnnouncementService())
      ],
      child: MaterialApp(
        title: 'SBBU e-Attendance',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        theme: UAppTheme.lightTheme,
        darkTheme: UAppTheme.darkTheme,
        home: const SplashScreen(),
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          OnboardingScreen.routeName: (_) => const OnboardingScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          TeacherRootScreen.routeName: (_) => const TeacherRootScreen(),
          StudentRootScreen.routeName: (_) => const StudentRootScreen(),
          StudentAttendanceHistoryScreen.routeName: (_) =>
          const StudentAttendanceHistoryScreen(),
          TeacherListScreen.routeName: (_) => const TeacherListScreen(),
          QRCodeScannerScreen.routeName: (_) => const QRCodeScannerScreen(),
          QRCodeGeneratorScreen.routeName: (_) =>
          const QRCodeGeneratorScreen(),
          StudentManagementScreen.routeName: (_) =>
          const StudentManagementScreen(),
          TeacherManagementScreen.routeName: (_) =>
          const TeacherManagementScreen(),
          ManageDepartmentScreen.routeName: (_) =>
          const ManageDepartmentScreen(),
          SubjectsManagementScreen.routeName: (_) =>
          const SubjectsManagementScreen(),
          SemesterManagementScreen.routeName: (_) =>
          const SemesterManagementScreen(),
          // AdminAnnouncementScreen.routeName: (_) =>
          // const AdminAnnouncementScreen(),
          StudentListScreen.routeName: (_) => const StudentListScreen(),
        },
      ),
    );
  }
}
