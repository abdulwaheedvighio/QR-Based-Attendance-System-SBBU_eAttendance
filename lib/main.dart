import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/attendance_service.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/department_service.dart';
import 'package:sbbu_e_attendance/src/service/semester_services.dart';
import 'package:sbbu_e_attendance/src/service/subjects_service.dart';
import 'package:sbbu_e_attendance/src/utils/theme/theme.dart';
import 'package:sbbu_e_attendance/src/views/auth_screens/login_screen/login_screen.dart';
import 'package:sbbu_e_attendance/src/views/onboarding_screen/onboarding_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_student/student_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/add_teacher/teacher_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/admin_announcement_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/manage_department_screen/manage_department_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/semester/semester_management_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/admin/subjects/add_subjects_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/chat/teacher_list_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/qr_code_scanner_screen/qr_code_scanner_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_attendance_history/student_attendance_history_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/student_root_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/qr_code_generate/teacher_qr_code_generate_screen.dart';
import 'package:sbbu_e_attendance/src/views/screens/teacher/teacher_root_screen.dart';
import 'package:sbbu_e_attendance/src/views/splash_screen/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context)=> UserDetailProvider()),
        ChangeNotifierProvider(create: (context)=> AuthService()),
        ChangeNotifierProvider(create: (context)=> AttendanceService()),
        ChangeNotifierProvider(create: (context)=> DepartmentServices()),
        ChangeNotifierProvider(create: (context)=> SubjectService()),
        ChangeNotifierProvider(create: (context)=> SemesterService()),
      ],
      child: MaterialApp(
        title: 'SBBU e-Attendance',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        theme: UAppTheme.lightTheme,
        darkTheme: UAppTheme.darkTheme,
        home: const SplashScreen(),
        routes: {
          SplashScreen.routeName : (context) => SplashScreen(),
          OnboardingScreen.routeName : (context) => OnboardingScreen(),
          LoginScreen.routeName : (context) => LoginScreen(),
          TeacherRootScreen.routeName : (context) => TeacherRootScreen(),
          StudentRootScreen.routeName : (context) => StudentRootScreen(),
          StudentAttendanceHistoryScreen.routeName : (context) => StudentAttendanceHistoryScreen(),
          TeacherListScreen.routeName : (context) => TeacherListScreen(),
          QRCodeScannerScreen.routeName : (context) => QRCodeScannerScreen(),
          QRCodeGeneratorScreen.routeName : (context) => QRCodeGeneratorScreen(),
          StudentManagementScreen.routeName : (context) => StudentManagementScreen(),
          TeacherManagementScreen.routeName : (context) => TeacherManagementScreen(),
          ManageDepartmentScreen.routeName : (context) => ManageDepartmentScreen(),
          SubjectsManagementScreen.routeName : (context) => SubjectsManagementScreen(),
          SemesterManagementScreen.routeName : (context) => SemesterManagementScreen(),
          AdminAnnouncementScreen.routeName : (context) => AdminAnnouncementScreen(),
        },
      ),
    );
  }
}

