import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../../data/networks/upload_file.dart';
import '../widgets/dialogs/camera_preview.dart';

/// Upload limits enforced by the backend.
class MediaLimits {
  MediaLimits._();

  static const postImageBytes = 5 * 1024 * 1024;

  /// The server allows 20 MB per request including form fields, so videos
  /// get a little headroom.
  static const postVideoBytes = 19 * 1024 * 1024;
  static const profileImageBytes = 2 * 1024 * 1024;

  static const postImageTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/gif',
  };
  static const postVideoTypes = {'video/mp4'};
  static const profileImageTypes = postImageTypes;

  static const extensions = {
    'image/jpeg': 'jpeg',
    'image/png': 'png',
    'image/webp': 'webp',
    'image/gif': 'gif',
    'video/mp4': 'mp4',
  };
}

/// Picks photos and videos on web and mobile, as in-memory files.
class MediaPicker {
  MediaPicker._();

  static final ImagePicker _picker = ImagePicker();

  static Future<UploadFile?> pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    return file == null ? null : fromXFile(file);
  }

  static Future<UploadFile?> pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    return file == null ? null : fromXFile(file);
  }

  /// Takes a photo. Uses the webcam preview on web and the system camera on
  /// phones.
  static Future<UploadFile?> capturePhoto(BuildContext context) async {
    if (kIsWeb) return capturePhotoWithCamera(context);
    final file = await _picker.pickImage(source: ImageSource.camera);
    return file == null ? null : fromXFile(file);
  }

  static Future<UploadFile> fromXFile(XFile file) async {
    final bytes = await file.readAsBytes();
    final header = bytes.length > 32 ? bytes.sublist(0, 32) : bytes;
    var mimeType =
        file.mimeType ??
        lookupMimeType(file.name, headerBytes: header) ??
        lookupMimeType('', headerBytes: header) ??
        'application/octet-stream';
    if (mimeType == 'image/jpg') mimeType = 'image/jpeg';
    return UploadFile(
      bytes: bytes,
      name: _nameWithExtension(file.name, mimeType),
      mimeType: mimeType,
    );
  }

  /// Error message, or null when [file] can be attached to a post.
  static String? validateForPost(UploadFile file) {
    if (MediaLimits.postImageTypes.contains(file.mimeType)) {
      return file.size > MediaLimits.postImageBytes
          ? 'Images must be 5 MB or smaller.'
          : null;
    }
    if (MediaLimits.postVideoTypes.contains(file.mimeType)) {
      return file.size > MediaLimits.postVideoBytes
          ? 'Videos must be 19 MB or smaller.'
          : null;
    }
    return 'Use a JPEG, PNG, WebP or GIF image, or an MP4 video.';
  }

  /// Error message, or null when [file] can be used as a profile picture.
  static String? validateForProfile(UploadFile file) {
    if (!MediaLimits.profileImageTypes.contains(file.mimeType)) {
      return 'Use a JPEG, PNG, WebP or GIF image.';
    }
    if (file.size > MediaLimits.profileImageBytes) {
      return 'Profile pictures must be 2 MB or smaller.';
    }
    return null;
  }

  /// The backend reads the extension from the file name (max 5 characters).
  static String _nameWithExtension(String name, String mimeType) {
    final extension = MediaLimits.extensions[mimeType];
    if (extension == null) return name.isEmpty ? 'upload' : name;
    final dot = name.lastIndexOf('.');
    final base = (dot > 0 ? name.substring(0, dot) : name).trim();
    return '${base.isEmpty ? 'upload' : base}.$extension';
  }
}
