import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

import '../models/chat.dart';
import '../models/message.dart';
import 'auth_service.dart';
import 'storage_service.dart';

class ChatService {
  ChatService._();

  static final _db = FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  /// One chat per pair of users: the id is both uids, sorted.
  static String chatIdWith(String otherUid) {
    final ids = [AuthService.uid, otherUid]..sort();
    return ids.join('_');
  }

  static CollectionReference<Map<String, dynamic>> _messages(String chatId) =>
      _chats.doc(chatId).collection('messages');

  /// The current user's chats, newest first. Sorted on the client so no
  /// composite Firestore index is needed.
  static Stream<List<Chat>> myChats() => _chats
          .where('members', arrayContains: AuthService.uid)
          .snapshots()
          .map((s) {
        final chats = s.docs.map(Chat.fromDoc).toList()
          ..sort((a, b) => (b.lastMessageTime ?? DateTime(2100))
              .compareTo(a.lastMessageTime ?? DateTime(2100)));
        return chats;
      });

  static Stream<List<Message>> messages(String chatId) => _messages(chatId)
      .orderBy('createdAt', descending: true)
      .limit(200)
      .snapshots()
      .map((s) => s.docs.map(Message.fromDoc).toList());

  static Future<void> sendText(String otherUid, String text) =>
      _send(otherUid, text: text.trim(), type: MessageType.text);

  static Future<void> sendImage(String otherUid, XFile file,
      {String caption = ''}) async {
    final chatId = chatIdWith(otherUid);
    final name = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
    final url = await StorageService.upload(file, 'chats/$chatId/$name');
    await _send(otherUid,
        text: caption.trim(), type: MessageType.image, imageUrl: url);
  }

  static Future<void> _send(
    String otherUid, {
    required String text,
    required MessageType type,
    String imageUrl = '',
  }) async {
    final me = AuthService.uid;
    final chatId = chatIdWith(otherUid);
    final preview = type == MessageType.image
        ? (text.isEmpty ? '📷 Photo' : '📷 $text')
        : text;

    final batch = _db.batch();
    batch.set(_messages(chatId).doc(), {
      'senderId': me,
      'text': text,
      'type': type.name,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'read': false,
    });
    batch.set(
      _chats.doc(chatId),
      {
        'members': [me, otherUid]..sort(),
        'lastMessage': preview,
        'lastSenderId': me,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unread': {otherUid: FieldValue.increment(1)},
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  /// Marks the other person's messages as read and clears my unread badge.
  static Future<void> markRead(String otherUid, List<Message> visible) async {
    final me = AuthService.uid;
    final chatId = chatIdWith(otherUid);
    final unread =
        visible.where((m) => m.senderId != me && !m.read).toList();
    final batch = _db.batch();
    for (final m in unread) {
      batch.update(_messages(chatId).doc(m.id), {'read': true});
    }
    batch.set(
      _chats.doc(chatId),
      {'unread': {me: 0}},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  static Future<void> editMessage(
          String otherUid, String messageId, String text) =>
      _messages(chatIdWith(otherUid))
          .doc(messageId)
          .update({'text': text.trim(), 'edited': true});

  static Future<void> deleteMessage(String otherUid, String messageId) =>
      _messages(chatIdWith(otherUid)).doc(messageId).delete();

  static Future<void> clearHistory(String otherUid) async {
    final chatId = chatIdWith(otherUid);
    final snap = await _messages(chatId).get();
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    batch.set(
      _chats.doc(chatId),
      {'lastMessage': '', 'unread': {AuthService.uid: 0}},
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}
