import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Memilih foto lalu mengubahnya jadi teks (data URI base64) supaya bisa
/// disimpan permanen. Path/blob dari galeri hilang saat app ditutup, tapi
/// data URI tidak. Foto dikecilkan agar muat di penyimpanan.
class ImageStore {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pick() async {
    final XFile? x = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );
    if (x == null) return null;
    final Uint8List bytes = await x.readAsBytes();
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }
}

/// Menampilkan gambar dari asset ATAU data URI hasil ImageStore.pick().
class AppImage extends StatelessWidget {
  final String path;
  final bool isAsset;
  final BoxFit fit;
  final double? height;

  const AppImage(this.path, {super.key, this.isAsset = false, this.fit = BoxFit.cover, this.height});

  @override
  Widget build(BuildContext context) {
    if (isAsset || !path.startsWith('data:')) {
      return Image.asset(path, fit: fit, height: height,
          errorBuilder: (c, e, s) => const Icon(Icons.broken_image, color: Colors.grey));
    }
    final bytes = UriData.parse(path).contentAsBytes();
    return Image.memory(bytes, fit: fit, height: height,
        errorBuilder: (c, e, s) => const Icon(Icons.broken_image, color: Colors.grey));
  }
}
