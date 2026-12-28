import 'dart:io';

import 'package:flutter/material.dart';
import '../../utils/disk_media_files.dart';

Future<void> showFullMediaPickerDialog(
  BuildContext context,
  ValueChanged<File> onSelected,
) async {
  await showDialog(
    context: context,
    builder: (context) =>
        Dialog.fullscreen(child: FullMediaUI(onSelected: onSelected)),
  );
}

class FullMediaUI extends StatefulWidget {
  final ValueChanged<File> onSelected;

  const FullMediaUI({super.key, required this.onSelected});

  @override
  State<FullMediaUI> createState() => _FullMediaUIState();
}

class _FullMediaUIState extends State<FullMediaUI> {
  List<File> files = [];
  void loadFiles() async {
    files = await loadDiskMedia();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadFiles();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close),
          ),
          title: DropdownMenu(
            dropdownMenuEntries: [
              DropdownMenuEntry(
                value: "camera",
                label: "Camera",
                labelWidget: Text("Camera"),
              ),
              DropdownMenuEntry(
                value: "downloads",
                label: "Downloads",
                labelWidget: Text("Downloads"),
              ),
              DropdownMenuEntry(
                value: "movies",
                label: "Movies",
                labelWidget: Text("Movies"),
              ),
              DropdownMenuEntry(
                value: "pictures",
                label: "Pictures",
                labelWidget: Text("Pictures"),
              ),
            ],
          ),
          trailing: IconButton(onPressed: () {}, icon: Icon(Icons.check)),
        ),
        // Images and videos
        Expanded(
          child: GridView(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
            ),
            children: [
              ...files.map(
                (fl) => InkWell(
                  onTap: () {
                    widget.onSelected(fl);
                    Navigator.pop(context);
                  },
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
        ),
      ],
    );
  }
}
