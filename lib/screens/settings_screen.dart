import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../providers/theme_provider.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../widgets/avatar.dart';
import 'profile_form_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final primary = Theme.of(context).colorScheme.primary;

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
          child: Text(title,
              style: TextStyle(color: primary, fontWeight: FontWeight.w600)),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: StreamBuilder<AppUser?>(
        stream: UserService.watch(AuthService.uid),
        builder: (context, snap) {
          final me = snap.data;
          return ListView(
            children: [
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: Avatar(user: me, radius: 30),
                title: Text(me?.name ?? '',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
                subtitle: Text(me == null ? '' : '@${me.username}'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: me == null
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProfileFormScreen(existing: me)),
                        ),
              ),
              if (me != null) ...[
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(me.email),
                  subtitle: const Text('Email'),
                ),
                if (me.bio.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(me.bio),
                    subtitle: const Text('Bio'),
                  ),
              ],
              const Divider(),
              section('Appearance'),
              RadioGroup<ThemeMode>(
                groupValue: theme.mode,
                onChanged: (m) => theme.setMode(m!),
                child: const Column(
                  children: [
                    RadioListTile(
                        value: ThemeMode.system, title: Text('System default')),
                    RadioListTile(value: ThemeMode.light, title: Text('Light')),
                    RadioListTile(value: ThemeMode.dark, title: Text('Dark')),
                  ],
                ),
              ),
              const Divider(),
              section('Account'),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title:
                    const Text('Log out', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  await AuthService.signOut();
                },
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('0gram · v1.0 · by Otabek Abdukarimov',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
