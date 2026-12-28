import 'dart:io';

import 'package:flutter/material.dart';
import '../../../../core/shared/utils/disk_media_files.dart';
import '../../../../core/shared/widgets/dialogs/camera_preview.dart';

class RecentMediaPicker extends StatefulWidget {
  final ValueChanged<File> onSelected;

  const RecentMediaPicker({super.key, required this.onSelected});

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
              onPressed: () async {
                final selectedFile = await launchCameraPreview(context);
                if (selectedFile != null) widget.onSelected(selectedFile);
              },
              icon: Icon(Icons.camera_alt_outlined),
            ),
          ),
          ...files.map(
            (fl) => InkWell(
              onTap: () => widget.onSelected(fl),
              child: Container(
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
          ),
        ],
      ),
    );
  }
}
