import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void showRepostOption(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (context) => BottomSheet(
      showDragHandle: true,
      onClosing: () {},
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
        
              onTap: () {},
              leading: Icon(LucideIcons.repeat),
              title: Text("Repost"),
              subtitle: Text("This post will be shown to your follwers"),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
        
              onTap: () {},
              leading: Icon(LucideIcons.penLine),
              title: Text("Quote"),
              subtitle: Text("Write down you own thaught or attach media file"),
            ),
            SizedBox(height: 10.0),
          ],
        ),
      ),
    ),
  );
}
