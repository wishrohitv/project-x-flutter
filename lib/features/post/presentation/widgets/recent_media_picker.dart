import 'dart:io';

import 'package:flutter/material.dart';
import 'package:memer_in/core/shared/utils/disk_media_files.dart';
import 'package:memer_in/core/shared/widgets/dialogs/camera_preview.dart';

class RecentMediaPicker extends StatefulWidget {
  const RecentMediaPicker({super.key});

  @override
  State<RecentMediaPicker> createState() => _RecentMediaPickerState();
}

class _RecentMediaPickerState extends State<RecentMediaPicker> {
  List<File> files = [];

  void getFiles() async {
    try {
      files = await loadDiskMedia();
      setState(() {});
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Permission denied: ${e.toString()}")),
      );
    }
  }

  @override
  void initState() {
    getFiles();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100.0,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          FittedBox(
            child: IconButton(
              onPressed: () {
                launchCameraPreview(context);
              },
              icon: Icon(Icons.camera_alt_outlined),
            ),
          ),
          ...files.map(
            (fl) => Container(
              margin: EdgeInsets.all(2.0),
              child: ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(10.0),
                child: Image.file(
                  fl,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.sms_failed_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
