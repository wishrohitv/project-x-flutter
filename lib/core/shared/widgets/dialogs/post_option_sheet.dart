import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void showPostOptionSheet(BuildContext context) {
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
            leading: Icon(LucideIcons.frown),
            title: Text("Not interested"),
          ),
          ListTile(
            onTap: () {},
            leading: Icon(LucideIcons.ban),
            title: Text("Block user"),
          ),
          ListTile(
            onTap: () {},
            leading: Icon(LucideIcons.arrowDownRightSquare300),
            title: Text("Report user"),
          ),
          ListTile(
            onTap: () {},
            leading: Icon(LucideIcons.arrowDownRightSquare300),
            title: Text("Report this post"),
          ),
        ],
      ),
    ),
  );
}
