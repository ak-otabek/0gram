import 'package:intl/intl.dart';

import '../models/app_user.dart';

class Fmt {
  Fmt._();

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Time shown in the chat list: "14:05", "Mon", or "12.03.26".
  static String chatListTime(DateTime? t) {
    if (t == null) return '';
    final now = DateTime.now();
    if (_sameDay(t, now)) return DateFormat.Hm().format(t);
    if (now.difference(t).inDays < 7) return DateFormat.E().format(t);
    return DateFormat('dd.MM.yy').format(t);
  }

  static String messageTime(DateTime t) => DateFormat.Hm().format(t);

  /// Date separator inside a chat: "Today", "Yesterday", "March 12".
  static String dayHeader(DateTime t) {
    final now = DateTime.now();
    if (_sameDay(t, now)) return 'Today';
    if (_sameDay(t, now.subtract(const Duration(days: 1)))) return 'Yesterday';
    if (t.year == now.year) return DateFormat.MMMMd().format(t);
    return DateFormat.yMMMMd().format(t);
  }

  static String presence(AppUser? user) {
    if (user == null) return '';
    if (user.isOnline) return 'online';
    final seen = user.lastSeen;
    if (seen == null) return 'last seen recently';
    final diff = DateTime.now().difference(seen);
    if (diff.inMinutes < 1) return 'last seen just now';
    if (diff.inMinutes < 60) return 'last seen ${diff.inMinutes} min ago';
    if (_sameDay(seen, DateTime.now())) {
      return 'last seen at ${DateFormat.Hm().format(seen)}';
    }
    if (diff.inDays < 7) {
      return 'last seen ${DateFormat.E().format(seen)} at ${DateFormat.Hm().format(seen)}';
    }
    return 'last seen ${DateFormat('dd.MM.yy').format(seen)}';
  }
}
