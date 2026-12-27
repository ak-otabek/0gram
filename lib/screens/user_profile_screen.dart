import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/user_service.dart';
import '../utils/format.dart';
import '../widgets/avatar.dart';
import 'chat_screen.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key, required this.user, this.fromChat = false});

  final AppUser user;
  final bool fromChat;

  @override
  Widget build(BuildContext context) {
    final headerColor =
        Theme.of(context).appBarTheme.backgroundColor ?? Colors.blue;

    return StreamBuilder<AppUser?>(
      stream: UserService.watch(user.uid),
      initialData: user,
      builder: (context, snap) {
        final u = snap.data ?? user;
        return Scaffold(
          appBar: AppBar(),
          body: ListView(
            children: [
              Container(
                color: headerColor,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Row(
                  children: [
                    Avatar(user: u, radius: 36),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(Fmt.presence(u),
                              style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: Text('@${u.username}'),
                subtitle: const Text('Username'),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: '@${u.username}'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Username copied')),
                  );
                },
              ),
              if (u.bio.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(u.bio),
                  subtitle: const Text('Bio'),
                ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FilledButton.icon(
                  onPressed: () {
                    if (fromChat) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => ChatScreen(other: u)),
                      );
                    }
                  },
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Send message'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
