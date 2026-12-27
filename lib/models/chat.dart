import 'package:cloud_firestore/cloud_firestore.dart';

class Chat {
  final String id;
  final List<String> members;
  final String lastMessage;
  final String lastSenderId;
  final DateTime? lastMessageTime;
  final Map<String, int> unread;

  const Chat({
    required this.id,
    required this.members,
    required this.lastMessage,
    required this.lastSenderId,
    required this.lastMessageTime,
    required this.unread,
  });

  factory Chat.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    final rawUnread = (map['unread'] as Map<String, dynamic>?) ?? {};
    return Chat(
      id: doc.id,
      members: List<String>.from(map['members'] as List? ?? const []),
      lastMessage: map['lastMessage'] as String? ?? '',
      lastSenderId: map['lastSenderId'] as String? ?? '',
      lastMessageTime: (map['lastMessageTime'] as Timestamp?)?.toDate(),
      unread: rawUnread.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0)),
    );
  }

  String otherMember(String myUid) =>
      members.firstWhere((m) => m != myUid, orElse: () => myUid);

  int unreadFor(String uid) => unread[uid] ?? 0;
}
