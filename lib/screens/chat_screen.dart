import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/message.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';
import '../utils/format.dart';
import '../widgets/avatar.dart';
import '../widgets/message_bubble.dart';
import 'image_viewer_screen.dart';
import 'user_profile_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.other});

  final AppUser other;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  late final String _chatId = ChatService.chatIdWith(widget.other.uid);
  late final Stream<List<Message>> _messages = ChatService.messages(_chatId);
  late final Stream<AppUser?> _otherStream = UserService.watch(widget.other.uid);

  bool _showEmoji = false;
  bool _uploading = false;
  Message? _editing;
  final Set<String> _markedRead = {};

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
    _focus.addListener(() {
      if (_focus.hasFocus && _showEmoji) setState(() => _showEmoji = false);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    try {
      if (_editing != null) {
        final id = _editing!.id;
        setState(() => _editing = null);
        await ChatService.editMessage(widget.other.uid, id, text);
      } else {
        await ChatService.sendText(widget.other.uid, text);
      }
    } catch (e) {
      _snack('Message not sent: $e');
    }
  }

  Future<void> _attach() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final file = await StorageService.pickImage(source: source);
    if (file == null) return;

    final caption = _input.text;
    _input.clear();
    setState(() => _uploading = true);
    try {
      await ChatService.sendImage(widget.other.uid, file, caption: caption);
    } catch (e) {
      _snack('Photo not sent: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _toggleEmoji() {
    if (_showEmoji) {
      _focus.requestFocus();
    } else {
      _focus.unfocus();
    }
    setState(() => _showEmoji = !_showEmoji);
  }

  Future<void> _messageActions(Message m) async {
    final mine = m.senderId == AuthService.uid;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            if (m.text.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Copy'),
                onTap: () => Navigator.pop(ctx, 'copy'),
              ),
            if (mine && m.type == MessageType.text)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit'),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            if (mine)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () => Navigator.pop(ctx, 'delete'),
              ),
          ],
        ),
      ),
    );

    switch (action) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: m.text));
        _snack('Copied');
      case 'edit':
        setState(() => _editing = m);
        _input.text = m.text;
        _focus.requestFocus();
      case 'delete':
        await ChatService.deleteMessage(widget.other.uid, m.id);
    }
  }

  Future<void> _clearHistory() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
            'This deletes every message in this chat for both of you.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) await ChatService.clearHistory(widget.other.uid);
  }

  void _openProfile(AppUser user) => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => UserProfileScreen(user: user, fromChat: true)),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: !_showEmoji,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _showEmoji = false);
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: StreamBuilder<AppUser?>(
            stream: _otherStream,
            initialData: widget.other,
            builder: (context, snap) {
              final u = snap.data ?? widget.other;
              return InkWell(
                onTap: () => _openProfile(u),
                child: Row(
                  children: [
                    Avatar(user: u, radius: 19),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 17)),
                          Text(
                            Fmt.presence(u),
                            style: TextStyle(
                              fontSize: 13,
                              color: u.isOnline
                                  ? const Color(0xFFB8E0FF)
                                  : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'profile') _openProfile(widget.other);
                if (v == 'clear') _clearHistory();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'profile', child: Text('View profile')),
                PopupMenuItem(value: 'clear', child: Text('Clear history')),
              ],
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF0E1621), Color(0xFF16232F)]
                  : const [Color(0xFFD5E6C6), Color(0xFFB9D7C9)],
            ),
          ),
          child: Column(
            children: [
              Expanded(child: _messageList()),
              if (_uploading) const LinearProgressIndicator(minHeight: 2),
              if (_editing != null) _editBanner(),
              _inputBar(),
              if (_showEmoji)
                SizedBox(
                  height: 280,
                  child: EmojiPicker(
                    textEditingController: _input,
                    config: Config(
                      height: 280,
                      checkPlatformCompatibility: true,
                      emojiViewConfig: EmojiViewConfig(
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        emojiSizeMax: 28,
                      ),
                      categoryViewConfig: CategoryViewConfig(
                        backgroundColor: Theme.of(context).colorScheme.surface,
                      ),
                      bottomActionBarConfig:
                          const BottomActionBarConfig(enabled: false),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _messageList() {
    return StreamBuilder<List<Message>>(
      stream: _messages,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final messages = snap.data!; // newest first
        final me = AuthService.uid;

        // Mark each incoming message read once (the stream re-fires while
        // the write is in flight, so remember what was already sent).
        final toMark = messages
            .where((m) =>
                m.senderId != me && !m.read && !_markedRead.contains(m.id))
            .toList();
        if (toMark.isNotEmpty) {
          _markedRead.addAll(toMark.map((m) => m.id));
          ChatService.markRead(widget.other.uid, toMark);
        }

        if (messages.isEmpty) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('👋', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 8),
                  Text('No messages here yet',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  Text('Send a message to start the chat.',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: messages.length,
          itemBuilder: (_, i) {
            final m = messages[i];
            final older = i + 1 < messages.length ? messages[i + 1] : null;
            final newDay = older == null ||
                Fmt.dayHeader(older.createdAt) != Fmt.dayHeader(m.createdAt);
            final bubble = MessageBubble(
              message: m,
              isMine: m.senderId == me,
              onLongPress: () => _messageActions(m),
              onImageTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ImageViewerScreen(url: m.imageUrl, heroTag: m.id),
                ),
              ),
            );
            if (!newDay) return bubble;
            return Column(
              children: [_DayChip(label: Fmt.dayHeader(m.createdAt)), bubble],
            );
          },
        );
      },
    );
  }

  Widget _editBanner() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
      child: Row(
        children: [
          Icon(Icons.edit, color: scheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit message',
                    style: TextStyle(
                        color: scheme.primary, fontWeight: FontWeight.w600)),
                Text(_editing!.text,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              setState(() => _editing = null);
              _input.clear();
            },
          ),
        ],
      ),
    );
  }

  Widget _inputBar() {
    final scheme = Theme.of(context).colorScheme;
    final hasText = _input.text.trim().isNotEmpty;
    return Container(
      color: scheme.surface,
      padding: EdgeInsets.only(
        left: 4,
        right: 4,
        top: 4,
        bottom: _showEmoji ? 4 : MediaQuery.paddingOf(context).bottom + 4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            onPressed: _toggleEmoji,
            icon: Icon(
              _showEmoji ? Icons.keyboard_outlined : Icons.emoji_emotions_outlined,
              color: scheme.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: TextField(
              controller: _input,
              focusNode: _focus,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                hintText: 'Message',
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (_editing == null)
            IconButton(
              onPressed: _uploading ? null : _attach,
              icon: Icon(Icons.attach_file, color: scheme.onSurfaceVariant),
            ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: hasText
                ? IconButton(
                    key: const ValueKey('send'),
                    onPressed: _send,
                    icon: Icon(
                      _editing != null ? Icons.check_circle : Icons.send,
                      color: scheme.primary,
                    ),
                  )
                : const SizedBox(key: ValueKey('none'), width: 8),
          ),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 13)),
      ),
    );
  }
}
