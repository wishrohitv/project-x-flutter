import 'dart:io';

// import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:memer_in/core/shared/widgets/dialogs/media_picker_fulldialog.dart';
import 'package:memer_in/features/post/bloc/post_bloc.dart';
import 'package:memer_in/features/post/data/models/ui/upload_post_model.dart';
import 'package:memer_in/features/post/presentation/widgets/recent_media_picker.dart';

class UploadPostScreen extends StatefulWidget {
  const UploadPostScreen({super.key});

  @override
  State<UploadPostScreen> createState() => _UploadPostScreenState();
}

class _UploadPostScreenState extends State<UploadPostScreen> {
  final TextEditingController _textEditingController = TextEditingController();
  File? file;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Create Post",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actionsPadding: const EdgeInsets.only(right: 10.0),
        actions: [
          OutlinedButton(
            style: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(Colors.white),
              backgroundColor: WidgetStatePropertyAll(
                Theme.of(context).primaryColor,
              ),
            ),
            onPressed: () {
              context.read<PostBloc>().add(
                PostUploadRequestedEvent(
                  UploadPostModel(
                    text: _textEditingController.text.trim(),
                    file: file,
                  ),
                ),
              );
            },
            child: Text("Post"),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              children: [
                DropdownMenu(
                  onSelected: (value) {
                    print(value);
                  },
                  menuStyle: MenuStyle(
                    backgroundColor: WidgetStatePropertyAll(Colors.transparent),
                    padding: WidgetStatePropertyAll(const EdgeInsets.all(0)),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(20.0),
                      ),
                    ),
                  ),
                  trailingIcon: Icon(LucideIcons.earth),
                  // label: Text("Visibility"),
                  textStyle: Theme.of(context).textTheme.headlineSmall,
                  selectOnly: true,
                  dropdownMenuEntries: [
                    DropdownMenuEntry(
                      value: true,
                      label: "Everyone",
                      trailingIcon: Icon(LucideIcons.earth),
                    ),
                    DropdownMenuEntry(
                      value: false,
                      label: "Private",
                      trailingIcon: Icon(LucideIcons.eyeClosed),
                    ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: TextField(
                controller: _textEditingController,
                maxLength: 200,
                maxLines: 30,
                decoration: InputDecoration(border: InputBorder.none),
              ),
            ),
            RecentMediaPicker(),
          ],
        ),
      ),
      persistentFooterButtons: [
        IconButton(
          onPressed: () async {
            showFullMediaPickerDialog(context);
          },
          icon: Icon(LucideIcons.image),
        ),
      ],
    );
  }
}
