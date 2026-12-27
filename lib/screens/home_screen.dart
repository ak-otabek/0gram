import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/chat.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/user_service.dart';
import '../utils/format.dart';
import '../widgets/app_drawer.dart';
import '../widgets/avatar.dart';
import 'chat_screen.dart';
import 'contacts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.me});

  final AppUser me;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final Stream<List<Chat>> _chats = ChatService.myChats();
  bool _searching = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    UserService.setOnline(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Presence: online while the app is in the foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    UserService.setOnline(state == AppLifecycleState.resumed);
  }

  void _openContacts() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ContactsScreen()),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(me: widget.me),
      appBar: AppBar(
        title: _searching
            ? TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'Search chats',
                  hintStyle: TextStyle(color: Colors.white70),
                  filled: false,
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
              )
            : const Text('0gram'),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New message',
        onPressed: _openContacts,
        child: const Icon(Icons.edit),
      ),
      body: StreamBuilder<List<Chat>>(
        stream: _chats,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Could not load chats:\n${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final chats = snap.data!;
          if (chats.isEmpty) {
            return _EmptyChats(onStart: _openContacts);
          }
          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, _) => const Divider(height: 0, indent: 80),
            itemBuilder: (_, i) => _ChatTile(chat: chats[i], query: _query),
          );
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({required this.chat, required this.query});

  final Chat chat;
  final String query;

  @override
  Widget build(BuildContext context) {
    final myUid = AuthService.uid;
    final otherUid = chat.otherMember(myUid);
    final unread = chat.unreadFor(myUid);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return StreamBuilder<AppUser?>(
      stream: UserService.watch(otherUid),
      builder: (context, snap) {
        final other = snap.data;
        if (query.isNotEmpty &&
            other != null &&
            !other.name.toLowerCase().contains(query) &&
            !other.username.toLowerCase().contains(query)) {
          return const SizedBox.shrink();
        }

        final mine = chat.lastSenderId == myUid;
        return ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: Avatar(user: other, radius: 27, showOnline: true),
          title: Text(
            other?.name ?? '…',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            chat.lastMessage.isEmpty
                ? 'No messages'
                : (mine ? 'You: ${chat.lastMessage}' : chat.lastMessage),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: muted),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.chatListTime(chat.lastMessageTime),
                style: TextStyle(fontSize: 12, color: muted),
              ),
              const SizedBox(height: 6),
              if (unread > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                )
              else
                const SizedBox(height: 18),
            ],
          ),
          onTap: other == null
              ? null
              : () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ChatScreen(other: other)),
                  ),
        );
      },
    );
  }
}

class _EmptyChats extends StatelessWidget {
  const _EmptyChats({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined,
                size: 80, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('No chats yet',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Find someone in Contacts and say hi.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
              onPressed: onStart,
              icon: const Icon(Icons.person_search),
              label: const Text('Find people'),
            ),
          ],
        ),
      ),
    );
  }
}
