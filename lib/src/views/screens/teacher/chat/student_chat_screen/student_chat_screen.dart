import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:sbbu_e_attendance/src/common/widgets/custom_text_widget.dart';
import 'package:sbbu_e_attendance/src/model/chat_model.dart';
import 'package:sbbu_e_attendance/src/model/students_model.dart';
import 'package:sbbu_e_attendance/src/provider/user_detail_provider.dart';
import 'package:sbbu_e_attendance/src/service/chat_services.dart';
import 'package:sbbu_e_attendance/src/utils/constants/colors.dart';

class StudentChatScreen extends StatefulWidget {
  final Students student;
  const StudentChatScreen({super.key, required this.student});

  @override
  State<StudentChatScreen> createState() => _StudentChatScreenState();
}

class _StudentChatScreenState extends State<StudentChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late ChatService chatService;
  late String currentUserId;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    chatService = Provider.of<ChatService>(context, listen: false);
    currentUserId = Provider.of<UserDetailProvider>(context, listen: false).userId;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // connect socket if available
      try {
         chatService.connectSocket(context, widget.student.sId ?? '');
      } catch (_) {}

      // fetch messages
      await chatService.fetchMessages(context, widget.student.sId ?? '', 'Student');

      // mark unseen as seen
      for (var msg in chatService.messages) {
        if (!msg.seen && msg.recieverId == currentUserId) {
          chatService.markMessageAsSeen(context, msg.id);
        }
      }

      // listen incoming messages to auto-mark seen + scroll
      chatService.socket?.on('receiveMessage', (data) {
        try {
          final incoming = ChatMessage.fromJson(Map<String, dynamic>.from(data));
          if (incoming.recieverId == currentUserId) {
            chatService.markMessageAsSeen(context, incoming.id);
          }
          Future.delayed(const Duration(milliseconds: 150), () {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(0.0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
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

    await chatService.sendMessage(context, text, widget.student.sId ?? '', 'Student');

    _controller.clear();
    await Future.delayed(const Duration(milliseconds: 120));
    if (_scrollController.hasClients) {
      _scrollController.animateTo(0.0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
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

    final avatarUrl = isMe
        ? Provider.of<UserDetailProvider>(context, listen: false).user?.profileImage ?? ''
        : widget.student.profileImage ?? '';

    final formattedTime = DateFormat('hh:mm a').format(msg.createdAt);

    final bubbleColor = isMe ? AppColors.primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade200);
    final textColor = isMe ? AppColors.darkTextPrimary : AppColors.darkTextPrimary;
    final timeColor = isMe ? Colors.white70 : Colors.black54;


    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            GestureDetector(
              onTap: () => _showFullImage(avatarUrl),
              child: CircleAvatar(
                radius: 16,
                backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : const AssetImage('assets/images/default_user.png') as ImageProvider,
              ),
            ),
          if (!isMe) const SizedBox(width: 8),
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
                    color: textColor
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formattedTime,
                        style: TextStyle(fontSize: 10, color: textColor),
                      ),
                      const SizedBox(width: 6),
                      if (isMe)
                        Icon(
                          msg.seen ? Icons.done_all : Icons.check,
                          size: 14,
                          color: msg.seen ? Colors.blueAccent : (isMe ? Colors.white70 : Colors.black45),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
          if (isMe)
            GestureDetector(
              onTap: () => _showFullImage(avatarUrl),
              child: CircleAvatar(
                radius: 16,
                backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : const AssetImage('assets/images/default_user.png') as ImageProvider,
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
        final msgs = service.messages.reversed.toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Row(
              children: [
                GestureDetector(
                  onTap: () => _showFullImage(widget.student.profileImage),
                  child: CircleAvatar(
                    backgroundImage: widget.student.profileImage != null
                        ? NetworkImage(widget.student.profileImage!)
                        : const AssetImage('assets/images/default_user.png') as ImageProvider,
                  ),
                ),
                const SizedBox(width: 10),
                Text(widget.student.studentName ?? "Chat"),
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
