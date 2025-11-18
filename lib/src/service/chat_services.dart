import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/api_config.dart';
import '../model/chat_model.dart';
import '../provider/user_detail_provider.dart';

class ChatService with ChangeNotifier {
  final String baseUrl = ApiConfig.baseUrl;
  IO.Socket? socket;

  List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  /// ⚡ Connect Socket.IO
  void connectSocket(BuildContext context, String receiverId) {
    final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
    final userId = userProvider.userId;

    socket = IO.io(
      baseUrl.replaceAll("/api", ""),
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setExtraHeaders({'Authorization': 'Bearer ${userProvider.token}'})
          .disableAutoConnect()
          .build(),
    );

    socket!.connect();

    socket!.onConnect((_) {
      debugPrint('✅ Connected to Socket.IO');
      socket!.emit('joinRoom', '${userId}_$receiverId');
    });

    socket!.on('receiveMessage', (data) {
      debugPrint('📩 New message received: $data');
      final msg = ChatMessage.fromJson(data);
      _messages.add(msg);
      notifyListeners();

      // Mark message as seen instantly if it's from the other user
      if (msg.senderId != userId) {
        markMessageAsSeen(context, msg.id ?? '');
      }
    });

    socket!.onDisconnect((_) => debugPrint('❌ Socket disconnected'));
  }

  /// 📨 Send message
  Future<void> sendMessage(BuildContext context, String text,
      String receiverId, String receiverModel) async {
    if (text.isEmpty) return;
    final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
    final url = Uri.parse('$baseUrl/chat/send');

    final senderRole = userProvider.user?.role ?? 'Student';
    final senderModel =
        senderRole[0].toUpperCase() + senderRole.substring(1).toLowerCase();
    final receiverModelCorrect =
        receiverModel[0].toUpperCase() + receiverModel.substring(1).toLowerCase();

    final body = {
      'senderId': userProvider.userId,
      'senderModel': senderModel,
      'recieverId': receiverId,
      'recieverModel': receiverModelCorrect,
      'message': text,
      "createdAt": DateTime.now().toIso8601String(), // FIX ✔
    };

    try {
      final res = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userProvider.token}',
        },
        body: jsonEncode(body),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        final newMsg = ChatMessage.fromJson(data['message'] ?? data);
        _messages.add(newMsg);
        notifyListeners();

        // 🔥 Send message instantly via socket
        socket?.emit('sendMessage', newMsg.toJson());
      } else {
        _showMessage(context, '❌ Failed to send message');
      }
    } catch (e) {
      debugPrint('Send Error: $e');
      _showMessage(context, e.toString());
    }
  }

  /// 📜 Fetch chat history
  Future<void> fetchMessages(
      BuildContext context, String receiverId, String receiverModel) async {
    _isLoading = true;
    notifyListeners();

    final userProvider = Provider.of<UserDetailProvider>(context, listen: false);

    final senderRole = userProvider.user?.role ?? 'Student';
    final senderModel =
        senderRole[0].toUpperCase() + senderRole.substring(1).toLowerCase();
    final receiverModelCorrect =
        receiverModel[0].toUpperCase() + receiverModel.substring(1).toLowerCase();

    final url = Uri.parse(
        '$baseUrl/chat/${userProvider.userId}/$senderModel/$receiverId/$receiverModelCorrect');

    try {
      final res = await http.get(url, headers: {
        'Authorization': 'Bearer ${userProvider.token}',
      });

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        List temp = data['messages'] ?? [];
        _messages = temp.map((e) => ChatMessage.fromJson(e)).toList();

        // 🔹 Auto mark unseen messages as seen
        for (var msg in _messages) {
          if (msg.senderId != userProvider.userId && !(msg.seen ?? false)) {
            markMessageAsSeen(context, msg.id ?? '');
          }
        }
      } else {
        _showMessage(context, 'Error: ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('Fetch Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ Mark message as seen
  Future<void> markMessageAsSeen(BuildContext context, String chatId) async {
    if (chatId.isEmpty) return;

    final userProvider = Provider.of<UserDetailProvider>(context, listen: false);
    final url = Uri.parse('$baseUrl/chat/seen');

    try {
      await http.put(url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${userProvider.token}',
          },
          body: jsonEncode({'chatId': chatId}));
    } catch (e) {
      debugPrint('Mark as Seen Error: $e');
    }
  }

  /// 🔌 Disconnect
  void disconnectSocket() {
    socket?.disconnect();
    socket = null;
  }

  void _showMessage(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}
