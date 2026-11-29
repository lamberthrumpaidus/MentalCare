import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoService {
  static final picker = ImagePicker();

  /// Foto dari kamera/pemilih gambar disalin dari direktori sementara
  /// ke folder dokumen aplikasi. Path hasil salinan disimpan di SQLite.
  static Future<String?> pickAndPersist(ImageSource source) async {
    final selected = await picker.pickImage(
      source: source, imageQuality: 75, maxWidth: 1500, maxHeight: 1500,
    );
    if (selected == null) return null;
    return persistXFile(selected);
  }

  static Future<String> persistXFile(XFile selected) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/bukti_pembayaran');
    if (!await folder.exists()) await folder.create(recursive: true);
    final path = selected.path.toLowerCase();
    final match = RegExp(r'\.(png|jpe?g|heic|webp)$').firstMatch(path);
    final ext = match?.group(1) ?? 'jpg';
    final dest = File('${folder.path}/bukti_${DateTime.now().microsecondsSinceEpoch}.$ext');
    await File(selected.path).copy(dest.path);
    return dest.path;
  }

  /// Memulihkan hasil pemilih gambar di Android setelah aktivitas
  /// dihentikan sistem saat aplikasi sedang di belakang layar.
  static Future<String?> recoverLostPhoto() async {
    final data = await picker.retrieveLostData();
    if (data.isEmpty || data.files == null || data.files!.isEmpty) return null;
    return persistXFile(data.files!.first);
  }
}
