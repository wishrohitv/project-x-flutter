import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void showAuthBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (context) => BottomSheet(
      showDragHandle: true,
      onClosing: () {},
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            onTap: () {},
            leading: Icon(LucideIcons.repeat),
            title: Text("Login"),
          ),
          ListTile(
            onTap: () {},
            leading: Icon(LucideIcons.penLine),
            title: Text("Block user"),
          ),
        ],
      ),
    ),
  );
}
