import 'dart:typed_data';

/// A file held in memory, ready to upload. Works the same on web and mobile.
class UploadFile {
  const UploadFile({
    required this.bytes,
    required this.name,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String name;
  final String mimeType;

  int get size => bytes.length;
  bool get isImage => mimeType.startsWith('image/');
  bool get isVideo => mimeType.startsWith('video/');
}
