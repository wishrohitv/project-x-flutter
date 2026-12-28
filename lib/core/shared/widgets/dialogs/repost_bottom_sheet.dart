import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

void showRepostOption(
  BuildContext context, {
  required bool isReposted,
  required VoidCallback repostClick,
  required VoidCallback quoteClick,
}) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle Indicator
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10.0),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Repost / Undo Repost Tile
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
            onTap: () {
              Navigator.pop(context);
              repostClick();
            },
            leading: Icon(
              EneftyIcons.repeat_outline,
              color: isReposted ? Theme.of(context).colorScheme.error : null,
            ),
            title: Text(
              isReposted ? "Undo Repost" : "Repost",
              style: TextStyle(
                color: isReposted ? Theme.of(context).colorScheme.error : null,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              isReposted
                  ? "Remove this post from your profile feed"
                  : "This post will be shown to your followers",
            ),
          ),

          // Quote Post Tile
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
            onTap: () {
              Navigator.pop(context);
              quoteClick();
            },
            leading: const Icon(EneftyIcons.edit_2_outline),
            title: const Text(
              "Quote",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              "Write down your own thoughts or attach a media file",
            ),
          ),

          const SizedBox(height: 12.0),
        ],
      ),
    ),
  );
}
