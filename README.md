# 0gram

A real-time messenger built with **Flutter** and **Firebase**.

Made by **Otabek Abdukarimov** ([@ak-otabek](https://github.com/ak-otabek)).

## Features

- Welcome slides, email sign-up / sign-in, password reset
- Profile setup: photo, name, unique @username, bio
- Chat list with last message, time, unread badge, online dot, search
- One-to-one real-time chat:
  - text, photos (gallery or camera) with captions, emoji picker
  - sent ✓ / read ✓✓ receipts, "edited" label, day separators
  - long-press to copy, edit or delete; clear history
  - full-screen zoomable photo viewer
- Online / "last seen" presence
- Contacts: everyone on 0gram, searchable by name or @username
- User profiles, settings, edit profile
- Light / dark / system theme (remembered on the device)

## Project layout

```
lib/
  main.dart                 app start, Firebase init, theme
  firebase_options.dart     placeholder — replaced by `flutterfire configure`
  models/                   AppUser, Chat, Message
  services/                 auth, users, chats/messages, storage uploads
  providers/                theme mode
  screens/                  welcome, login, profile form, home, contacts,
                            chat, user profile, settings, image viewer
  widgets/                  avatar, message bubble, drawer
firestore.rules             database security rules
storage.rules               file upload security rules
```

## Connect Firebase (one time)

1. **Create a project** at <https://console.firebase.google.com> → *Add project*.
2. In the project, turn on:
   - **Authentication** → *Get started* → *Email/Password* → Enable.
   - **Firestore Database** → *Create database* (production mode, nearest region).
   - **Storage** → *Get started*. Uploading photos needs this. New projects may
     have to switch to the Blaze plan to use Storage; the free usage tier
     still applies.
3. **Install the CLIs** (once per computer):
   ```powershell
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```
   Add `%LOCALAPPDATA%\Pub\Cache\bin` to your PATH if `flutterfire` is not found.
4. **Link the app** — from the project folder:
   ```powershell
   flutterfire configure
   ```
   Pick your project and the platforms (android, ios, web). This overwrites
   `lib/firebase_options.dart` with your real config.
5. **Publish the security rules**: copy `firestore.rules` into
   *Firestore → Rules* and `storage.rules` into *Storage → Rules* in the
   console, then click *Publish*.

## Run it

```powershell
flutter pub get
flutter run                                     # phone or emulator
flutter run -d chrome --no-tree-shake-icons     # in the browser
```

> **Windows note:** on this PC, Smart App Control blocks Flutter's
> `font-subset.exe`, so release/web builds need `--no-tree-shake-icons`.

To try chatting, sign up with two different emails (for example, one in Chrome
and one on your phone), and find each other under **Contacts**.

## Android setup still needed

`flutter doctor` reported:

- *cmdline-tools component is missing* — Android Studio → More Actions →
  SDK Manager → SDK Tools → tick **Android SDK Command-line Tools** → Apply.
- *Android license status unknown* — run `flutter doctor --android-licenses`
  and accept.
