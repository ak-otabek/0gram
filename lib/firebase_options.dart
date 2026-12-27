// PLACEHOLDER — replace this file by running:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// from the project folder. That command creates your real Firebase config
// and overwrites this file. Until then, the app shows a "Firebase setup
// required" screen instead of crashing.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured yet. Run `flutterfire configure` in the '
      'project folder to generate lib/firebase_options.dart.',
    );
  }
}
