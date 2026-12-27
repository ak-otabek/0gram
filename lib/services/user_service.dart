import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class UserService {
  UserService._();

  static final _users = FirebaseFirestore.instance.collection('users');

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static Stream<AppUser?> watch(String uid) => _users.doc(uid).snapshots().map(
        (s) => s.exists ? AppUser.fromMap(s.data()!) : null,
      );

  static Future<AppUser?> get(String uid) async {
    final snap = await _users.doc(uid).get();
    return snap.exists ? AppUser.fromMap(snap.data()!) : null;
  }

  static Stream<List<AppUser>> watchAll() => _users
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map((d) => AppUser.fromMap(d.data())).toList());

  static Future<bool> isUsernameTaken(String username, {String? exceptUid}) async {
    final q = await _users
        .where('usernameLower', isEqualTo: username.toLowerCase())
        .limit(1)
        .get();
    return q.docs.any((d) => d.id != exceptUid);
  }

  static Future<void> createProfile(AppUser user) =>
      _users.doc(user.uid).set(user.toMap());

  static Future<void> updateProfile({
    String? name,
    String? username,
    String? bio,
    String? photoUrl,
  }) {
    final data = <String, dynamic>{
      'name': ?name,
      'username': ?username,
      'usernameLower': ?username?.toLowerCase(),
      'bio': ?bio,
      'photoUrl': ?photoUrl,
    };
    return _users.doc(_uid).update(data);
  }

  static Future<void> setOnline(bool online) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _users.doc(uid).update({
        'isOnline': online,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Profile may not exist yet (still on the setup screen).
    }
  }
}
