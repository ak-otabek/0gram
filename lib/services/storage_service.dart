import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  StorageService._();

  static final _picker = ImagePicker();

  static Future<XFile?> pickImage({ImageSource source = ImageSource.gallery}) =>
      _picker.pickImage(source: source, imageQuality: 80, maxWidth: 1600);

  /// Uploads [file] to [path] in Firebase Storage and returns its download URL.
  /// Reads bytes so it works on Android, iOS and web alike.
  static Future<String> upload(XFile file, String path) async {
    final bytes = await file.readAsBytes();
    final ref = FirebaseStorage.instance.ref(path);
    await ref.putData(
      bytes,
      SettableMetadata(contentType: file.mimeType ?? 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
