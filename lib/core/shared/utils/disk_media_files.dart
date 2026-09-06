import 'dart:io';

import 'handle_permission.dart';
import 'package:mime/mime.dart';

Future<List<File>> loadDiskMedia({String defaultDir = "Download"}) async {
  try {
    List<FileSystemEntity>? files;
    final List<File> diskMediaFiles = [];
    if (Platform.isAndroid) {
      final r = await handleMediaPermission();
      if (!r) throw "Permission denied";
    }

    Directory? path = Platform.isAndroid
        ? Directory("/storage/emulated/0")
        : Directory("/home/${Platform.environment['USER']}/Downloads");
    files = path.listSync(recursive: true);

    // print(files);

    files.forEach((p) {
      final f = lookupMimeType(p.path);
      // print(f);
      if (p is Directory) {
        // print("Directoryt $p");
      }
      final allowed = ["image/jpeg", "image/webp", "image/png"];
      if (allowed.contains(f)) {
        diskMediaFiles.add(File(p.path));
      }
    });
    return diskMediaFiles;
  } on Exception catch (_) {
    rethrow;
  }
}
