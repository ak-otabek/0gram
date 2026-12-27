import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';
import '../widgets/avatar.dart';

/// Creates the profile after sign-up, or edits it when [existing] is given.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key, this.existing});

  final AppUser? existing;

  bool get isEditing => existing != null;

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _username = TextEditingController(text: widget.existing?.username);
  late final _bio = TextEditingController(text: widget.existing?.bio);
  XFile? _photo;
  Uint8List? _photoBytes;
  bool _busy = false;
  String? _error;

  static final _usernamePattern = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]{3,31}$');

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await StorageService.pickImage();
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _photo = file;
      _photoBytes = bytes;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final uid = AuthService.uid;
      final username = _username.text.trim();
      if (await UserService.isUsernameTaken(username, exceptUid: uid)) {
        setState(() => _error = '@$username is already taken.');
        return;
      }

      String? photoUrl;
      if (_photo != null) {
        photoUrl = await StorageService.upload(_photo!, 'avatars/$uid.jpg');
      }

      if (widget.isEditing) {
        await UserService.updateProfile(
          name: _name.text.trim(),
          username: username,
          bio: _bio.text.trim(),
          photoUrl: photoUrl,
        );
        if (mounted) Navigator.pop(context);
      } else {
        await UserService.createProfile(AppUser(
          uid: uid,
          name: _name.text.trim(),
          username: username,
          email: AuthService.currentUser?.email ?? '',
          bio: _bio.text.trim(),
          photoUrl: photoUrl ?? '',
          isOnline: true,
          lastSeen: DateTime.now(),
        ));
        // AuthGate notices the new profile and opens the chats.
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.existing ??
        AppUser(
          uid: AuthService.currentUser?.uid ?? '',
          name: _name.text,
          username: '',
          email: '',
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit profile' : 'Your profile'),
        actions: [
          if (!widget.isEditing)
            TextButton(
              onPressed: AuthService.signOut,
              child: const Text('Cancel', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    _photoBytes != null
                        ? CircleAvatar(
                            radius: 56,
                            backgroundImage: MemoryImage(_photoBytes!),
                          )
                        : Avatar(user: preview, radius: 56),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: const Icon(Icons.camera_alt,
                            size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _pickPhoto,
                child: const Text('Set profile photo'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _username,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixText: '@',
                prefixIcon: Icon(Icons.alternate_email),
                helperText: 'Others can find you by this name.',
              ),
              validator: (v) => _usernamePattern.hasMatch(v?.trim() ?? '')
                  ? null
                  : '4–32 characters: letters, numbers, _ (start with a letter)',
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _bio,
              maxLength: 120,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: 'Bio (optional)',
                prefixIcon: Icon(Icons.info_outline),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text(widget.isEditing ? 'Save' : 'Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
