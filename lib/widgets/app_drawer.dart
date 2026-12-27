import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../providers/theme_provider.dart';
import '../screens/contacts_screen.dart';
import '../screens/settings_screen.dart';
import '../services/auth_service.dart';
import 'avatar.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.me});

  final AppUser? me;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDark(context);
    final headerColor =
        Theme.of(context).appBarTheme.backgroundColor ?? Colors.blue;

    void open(Widget page) {
      Navigator.pop(context);
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: headerColor,
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.paddingOf(context).top + 20, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Avatar(user: me, radius: 32),
                    const Spacer(),
                    IconButton(
                      tooltip: isDark ? 'Light mode' : 'Dark mode',
                      onPressed: () => themeProvider.toggle(context),
                      icon: Icon(
                        isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  me?.name ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  me == null ? '' : '@${me!.username}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Contacts'),
            onTap: () => open(const ContactsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () => open(const SettingsScreen()),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log out'),
            onTap: () async {
              Navigator.pop(context);
              await AuthService.signOut();
            },
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              '0gram · v1.0',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
