import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../utils/format.dart';
import '../widgets/avatar.dart';
import 'chat_screen.dart';

/// Everyone on 0gram; search by name or @username and start a chat.
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  late final Stream<List<AppUser>> _users = UserService.watchAll();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search name or @username',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(
                  () => _query = v.toLowerCase().replaceFirst('@', '')),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<AppUser>>(
              stream: _users,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = snap.data!
                    .where((u) => u.uid != AuthService.uid)
                    .where((u) =>
                        _query.isEmpty ||
                        u.name.toLowerCase().contains(_query) ||
                        u.username.toLowerCase().contains(_query))
                    .toList()
                  ..sort((a, b) {
                    if (a.isOnline != b.isOnline) return a.isOnline ? -1 : 1;
                    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
                  });

                if (users.isEmpty) {
                  return Center(
                    child: Text(
                      _query.isEmpty
                          ? 'Nobody else is here yet.\nInvite a friend to sign up!'
                          : 'No one matches "$_query".',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (_, i) {
                    final u = users[i];
                    return ListTile(
                      leading: Avatar(user: u, radius: 24, showOnline: true),
                      title: Text(u.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '@${u.username} · ${Fmt.presence(u)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: u.isOnline
                              ? Theme.of(context).colorScheme.primary
                              : muted,
                        ),
                      ),
                      onTap: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => ChatScreen(other: u)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
