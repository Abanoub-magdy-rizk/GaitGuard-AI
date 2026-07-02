import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime sentAt;
  final bool read;

  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.sentAt,
    this.read = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'sentAt': Timestamp.fromDate(sentAt),
      'read': read,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map, String id) {
    final rawTime = map['sentAt'];
    DateTime time;
    if (rawTime is Timestamp) {
      time = rawTime.toDate();
    } else {
      time = DateTime.tryParse(rawTime?.toString() ?? '') ?? DateTime.now();
    }

    return ChatMessage(
      id: id,
      chatId: map['chatId']?.toString() ?? '',
      senderId: map['senderId']?.toString() ?? '',
      receiverId: map['receiverId']?.toString() ?? '',
      text: map['text']?.toString() ?? '',
      sentAt: time,
      read: map['read'] == true,
    );
  }
}
