import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class PhotoService {
  static final picker = ImagePicker();
  static Future<String?> pickAndPersist(ImageSource source) async {
    final selected = await picker.pickImage(source: source, imageQuality: 75,
      maxWidth: 1500, maxHeight: 1500);
    if (selected == null) return null;
    return persistXFile(selected);
  }
  static Future<String> persistXFile(XFile selected) async {
    final bytes = await selected.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      throw StateError('Ukuran foto maksimal 5 MB.');
    }
    final name = selected.name.toLowerCase();
    final mime = selected.mimeType ?? (name.endsWith('.png') ? 'image/png' :
      name.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
    if (!['image/png','image/jpeg','image/webp'].contains(mime)) {
      throw StateError('Gunakan foto JPG, PNG, atau WebP.');
    }
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }
  static Future<String?> recoverLostPhoto() async => null;
}
