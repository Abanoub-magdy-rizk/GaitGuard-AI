import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';

class FirestoreChatService {
  FirestoreChatService._();

  static final FirestoreChatService instance = FirestoreChatService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String chatIdFor(String firstUserId, String secondUserId) {
    final ids = [firstUserId, secondUserId]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatMessage.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
    String senderName = '',
    String receiverName = '',
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final chatId = chatIdFor(senderId, receiverId);
    final now = DateTime.now();
    final messageRef = _firestore.collection('chats').doc(chatId).collection('messages').doc();

    final message = ChatMessage(
      id: messageRef.id,
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      text: trimmed,
      sentAt: now,
    );

    await _firestore.collection('chats').doc(chatId).set({
      'chatId': chatId,
      'members': [senderId, receiverId],
      'memberNames': {
        senderId: senderName,
        receiverId: receiverName,
      },
      'lastMessage': trimmed,
      'lastMessageAt': Timestamp.fromDate(now),
      'lastSenderId': senderId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await messageRef.set(message.toMap());
  }
}
