import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String username;
  final String email;
  final String bio;
  final String photoUrl;
  final bool isOnline;
  final DateTime? lastSeen;

  const AppUser({
    required this.uid,
    required this.name,
    required this.username,
    required this.email,
    this.bio = '',
    this.photoUrl = '',
    this.isOnline = false,
    this.lastSeen,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        uid: map['uid'] as String? ?? '',
        name: map['name'] as String? ?? '',
        username: map['username'] as String? ?? '',
        email: map['email'] as String? ?? '',
        bio: map['bio'] as String? ?? '',
        photoUrl: map['photoUrl'] as String? ?? '',
        isOnline: map['isOnline'] as bool? ?? false,
        lastSeen: (map['lastSeen'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'username': username,
        'usernameLower': username.toLowerCase(),
        'email': email,
        'bio': bio,
        'photoUrl': photoUrl,
        'isOnline': isOnline,
        'lastSeen': lastSeen == null ? null : Timestamp.fromDate(lastSeen!),
      };

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
