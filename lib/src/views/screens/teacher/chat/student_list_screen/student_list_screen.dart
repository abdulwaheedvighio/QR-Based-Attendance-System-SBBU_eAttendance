import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sbbu_e_attendance/src/common/widgets/full_image_view.dart';
import 'package:sbbu_e_attendance/src/model/students_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/auth_service.dart';
import 'package:sbbu_e_attendance/src/service/chat_services.dart';
import '../student_chat_screen/student_chat_screen.dart';

class StudentListScreen extends StatefulWidget {
  static const routeName = "StudentListScreen";
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  StudentModel? studentModel;
  bool isLoading = true;
  String currentUserId = '';

  @override
  void initState() {
    super.initState();
    currentUserId = Provider.of<UserDetailProvider>(context, listen: false).userId ?? '';
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final data = await authService.getAllStudents(context);
    if (mounted) {
      setState(() {
        studentModel = data;
        isLoading = false;
      });
    }
  }

  void _openImageView(String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenImageView(imageUrl: imageUrl),
      ),
    );
  }

  bool hasUnreadMessages(String studentId) {
    final chatService = Provider.of<ChatService>(context, listen: false);
    return chatService.messages.any((msg) =>
    msg.senderId == studentId &&
        msg.recieverId == currentUserId &&
        !msg.seen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Student"),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : studentModel == null || studentModel!.students!.isEmpty
          ? const Center(child: Text("No students found"))
          : ListView.builder(
        itemCount: studentModel!.students!.length,
        itemBuilder: (context, index) {
          final student = studentModel!.students![index];
          final imageUrl = student.profileImage ?? '';
          final unread = hasUnreadMessages(student.sId ?? '');

          return ListTile(
            leading: GestureDetector(
              onTap: () {
                if (imageUrl.isNotEmpty) _openImageView(imageUrl);
              },
              child: Hero(
                tag: imageUrl,
                child: CircleAvatar(
                  radius: 24,
                  backgroundImage: imageUrl.isNotEmpty
                      ? NetworkImage(imageUrl)
                      : const AssetImage('assets/images/default_user.png')
                  as ImageProvider,
                ),
              ),
            ),
            title: Text(student.studentName ?? "Unknown"),
            subtitle: Text(
              "${student.department ?? ''} | ${student.semester ?? ''}",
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
                  builder: (_) => StudentChatScreen(student: student),
                ),
              ).then((_) => setState(() {})); // refresh dot after chat
            },
          );
        },
      ),
    );
  }
}
