import 'package:material_ui/material_ui.dart';

/// Shown when Firebase hasn't been configured yet, instead of a crash.
class SetupRequiredScreen extends StatelessWidget {
  const SetupRequiredScreen({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 64, color: Colors.orange),
              const SizedBox(height: 20),
              Text(
                'Firebase setup required',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const Text(
                '0gram stores accounts and messages in Firebase. Connect a '
                'Firebase project by running these commands in the '
                'project folder, then restart the app:',
              ),
              const SizedBox(height: 16),
              const SelectableText(
                'dart pub global activate flutterfire_cli\nflutterfire configure',
                style: TextStyle(fontFamily: 'monospace'),
              ),
              const SizedBox(height: 16),
              const Text('See README.md for the full steps.'),
              const SizedBox(height: 24),
              Text(
                error.toString(),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
