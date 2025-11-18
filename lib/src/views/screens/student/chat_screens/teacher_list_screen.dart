import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/model/teacher_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/chat_services.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';
import 'package:sbbu_e_attendance/src/views/screens/student/chat_screens/chat_screen.dart';

class TeacherListScreen extends StatefulWidget {
  static const routeName = "/TeacherListScreen";
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  TeacherModel? teacherModel;
  bool isLoading = true;
  String currentUserId = '';

  @override
  void initState() {
    super.initState();
    currentUserId = Provider.of<UserDetailProvider>(context, listen: false).userId ?? '';
    fetchTeachers();
  }

  Future<void> fetchTeachers() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final data = await authService.getAllTeachers(context);
    if (mounted) {
      setState(() {
        teacherModel = data;
        isLoading = false;
      });
    }
  }

  void _showFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.error, size: 40, color: Colors.red),
            ),
          ),
        ),
      ),
    );
  }

  bool hasUnreadMessages(String teacherId) {
    final chatService = Provider.of<ChatService>(context, listen: false);
    return chatService.messages.any((msg) =>
    msg.senderId == teacherId &&
        msg.recieverId == currentUserId &&
        !msg.seen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Teacher"),
        backgroundColor: AppColors.primary,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : teacherModel == null || teacherModel!.teachers!.isEmpty
          ? const Center(child: Text("No teachers found"))
          : ListView.builder(
        itemCount: teacherModel!.teachers!.length,
        itemBuilder: (context, index) {
          final teacher = teacherModel!.teachers![index];
          final imageUrl = teacher.profileImage ?? '';
          final unread = hasUnreadMessages(teacher.sId ?? '');

          return ListTile(
            leading: GestureDetector(
              onTap: () {
                if (imageUrl.isNotEmpty) _showFullImage(imageUrl);
              },
              child: CircleAvatar(
                radius: 24,
                backgroundImage: imageUrl.isNotEmpty
                    ? NetworkImage(imageUrl)
                    : const AssetImage('assets/images/default_user.png')
                as ImageProvider,
              ),
            ),
            title: Text(teacher.teacherName ?? "Unknown"),
            subtitle: Text(
              (teacher.subjects != null && teacher.subjects!.isNotEmpty)
                  ? teacher.subjects!.join(", ")
                  : "No subject listed",
              style: const TextStyle(color: Colors.grey),
            ),
            trailing: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.message, color: Colors.blue),
                if (unread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TeacherChatScreen(teachers: teacher),
                ),
              ).then((_) => setState(() {})); // refresh dot after chat
            },
          );
        },
      ),
    );
  }
}
