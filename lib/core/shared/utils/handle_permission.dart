import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

Future<bool> handleMediaPermission() async {
  // Request media or storage permission based on Android Version
  if (await Permission.storage.request().isGranted ||
      await Permission.photos.request().isGranted) {
    return true;
  } else {
    debugPrint("Storage permission denied.");
    return false;
  }
}
