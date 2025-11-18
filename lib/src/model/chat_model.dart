class ChatMessage {
  final String id;
  final String senderId;
  final String senderModel;
  final String recieverId;
  final String recieverModel;
  final String message;
  final bool seen;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderModel,
    required this.recieverId,
    required this.recieverModel,
    required this.message,
    required this.seen,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['_id'] ?? '',
      senderId: json['senderId'] ?? '',
      senderModel: json['senderModel'] ?? '',
      recieverId: json['recieverId'] ?? '',
      recieverModel: json['recieverModel'] ?? '',
      message: json['message'] ?? '',
      seen: json['seen'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'senderModel': senderModel,
      'recieverId': recieverId,
      'recieverModel': recieverModel,
      'message': message,

    };
  }
}
