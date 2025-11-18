import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/chat_model.dart';
import 'package:sbbu_e_attendance/src/model/teacher_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/chat_services.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class TeacherChatScreen extends StatefulWidget {
  final Teachers teachers;
  const TeacherChatScreen({super.key, required this.teachers});

  @override
  State<TeacherChatScreen> createState() => _TeacherChatScreenState();
}

class _TeacherChatScreenState extends State<TeacherChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late ChatService chatService;
  late String currentUserId;
  bool _isSending = false;

  @override
  void initState()  {
    super.initState();
    chatService = Provider.of<ChatService>(context, listen: false);
    currentUserId = Provider.of<UserDetailProvider>(context, listen: false).userId;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // 1) connect socket for real-time (if service has it enabled)
      try {
         chatService.connectSocket(context, widget.teachers.sId ?? '');
      } catch (_) {}

      // 2) fetch existing messages
      await chatService.fetchMessages(context, widget.teachers.sId ?? '', 'Teacher');

      // 3) If there are unseen messages where I am the recipient, mark them seen
      for (var msg in chatService.messages) {
        if (!msg.seen && msg.recieverId == currentUserId) {
          chatService.markMessageAsSeen(context, msg.id);
        }
      }

      // 4) Listen for incoming socket messages to auto-mark seen + scroll
      chatService.socket?.on('receiveMessage', (data) {
        try {
          final incoming = ChatMessage.fromJson(Map<String, dynamic>.from(data));

          if (incoming.recieverId == currentUserId) {
            chatService.markMessageAsSeen(context, incoming.id);
          }

          Future.delayed(const Duration(milliseconds: 150), () {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                0.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
              );
            }
          });
        } catch (_) {}
      });

    });
  }

  @override
  void dispose() {
    chatService.socket?.off('receiveMessage');
    chatService.disconnectSocket();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true);
    // await service send (service will add message to its list and emit)
    await chatService.sendMessage(context, text, widget.teachers.sId ?? '', 'Teacher');

    // clear input and scroll
    _controller.clear();
    await Future.delayed(const Duration(milliseconds: 120));
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
    setState(() => _isSending = false);
  }

  void _showFullImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(child: Image.network(imageUrl)),
        ),
      ),
    );
  }

  Widget _buildMessage(ChatMessage msg) {
    final isMe = msg.senderId == currentUserId;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Avatar
    final avatarUrl = isMe
        ? Provider.of<UserDetailProvider>(context, listen: false).user?.profileImage ?? ''
        : widget.teachers.profileImage ?? '';

    // Format time: "12:45 PM"
    String formattedTime = '';
    try {
      formattedTime = DateFormat('hh:mm a').format(msg.createdAt);
    } catch (_) {
      formattedTime = '';
    }

    // Bubble + Text color using your AppColors
    final bubbleColor = isMe ? AppColors.primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade200);
    final textColor = isMe ? AppColors.darkTextPrimary : AppColors.darkTextPrimary;
    final timeColor = isMe ? Colors.white70 : Colors.black54;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Receiver avatar
          if (!isMe)
            GestureDetector(
              onTap: () => _showFullImage(avatarUrl),
              child: CircleAvatar(
                radius: 16,
                backgroundImage: avatarUrl.isNotEmpty
                    ? NetworkImage(avatarUrl)
                    : const AssetImage('assets/images/default_user.png') as ImageProvider,
              ),
            ),
          if (!isMe) const SizedBox(width: 8),

          // Message bubble
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextWidget(
                    text: msg.message,
                    fontSize: 14,
                    color: textColor,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Formatted time
                      Text(
                        formattedTime,
                        style: TextStyle(fontSize: 10, color: textColor),
                      ),
                      const SizedBox(width: 6),
                      // ✅ Only show blue ticks for sender
                      if (isMe)
                        Icon(
                          msg.seen ? Icons.done_all : Icons.check,
                          size: 14,
                          color: msg.seen ? Colors.blueAccent : Colors.white70,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (isMe) const SizedBox(width: 8),
          // Sender avatar
          if (isMe)
            GestureDetector(
              onTap: () => _showFullImage(avatarUrl),
              child: CircleAvatar(
                radius: 16,
                backgroundImage: avatarUrl.isNotEmpty
                    ? NetworkImage(avatarUrl)
                    : const AssetImage('assets/images/default_user.png') as ImageProvider,
              ),
            ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<ChatService>(
      builder: (_, service, __) {
        // messages reversed by service; we want newest at bottom visually, but we use reverse listView
        final msgs = service.messages.reversed.toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Row(
              children: [
                GestureDetector(
                  onTap: () => _showFullImage(widget.teachers.profileImage),
                  child: CircleAvatar(
                    backgroundImage: widget.teachers.profileImage != null
                        ? NetworkImage(widget.teachers.profileImage!)
                        : const AssetImage('assets/images/default_user.png') as ImageProvider,
                  ),
                ),
                const SizedBox(width: 10),
                Text(widget.teachers.teacherName ?? "Chat"),
              ],
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: msgs.length,
                  itemBuilder: (_, index) => _buildMessage(msgs[index]),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                color: isDark ? Colors.transparent : null,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: "Type a message...",
                          filled: true,
                          fillColor: isDark ? AppColors.primaryDark : AppColors.lightCard,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary,
                      child: IconButton(
                        icon: _isSending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.send, color: Colors.white),
                        onPressed: _isSending ? null : _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
