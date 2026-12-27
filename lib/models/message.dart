import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image }

class Message {
  final String id;
  final String senderId;
  final String text;
  final MessageType type;
  final String imageUrl;
  final DateTime createdAt;
  final bool read;
  final bool edited;

  const Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.type,
    required this.createdAt,
    this.imageUrl = '',
    this.read = false,
    this.edited = false,
  });

  factory Message.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return Message(
      id: doc.id,
      senderId: map['senderId'] as String? ?? '',
      text: map['text'] as String? ?? '',
      type: map['type'] == 'image' ? MessageType.image : MessageType.text,
      imageUrl: map['imageUrl'] as String? ?? '',
      // serverTimestamp is null locally until the write is confirmed.
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      read: map['read'] as bool? ?? false,
      edited: map['edited'] as bool? ?? false,
    );
  }

  String get preview => type == MessageType.image
      ? (text.isEmpty ? '📷 Photo' : '📷 $text')
      : text;
}
