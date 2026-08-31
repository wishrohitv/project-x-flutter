import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:memer_in/core/themes/app_colors.dart';

class NotificationReplyWidget extends StatelessWidget {
  final bool isRead;
  const NotificationReplyWidget({super.key, required this.isRead});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: isRead ? null : const Color.fromARGB(75, 233, 167, 246),
        border: Border(
          bottom: BorderSide(color: AppColors.grayColor, width: 0.3),
          top: BorderSide.none,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 4.0,
            children: [
              Text("New reply", style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
          Row(
            spacing: 8.0,
            children: [
              Icon(
                LucideIcons.textQuote,
                color: Theme.of(context).primaryColor,
                size: 30.0,
              ),
              SizedBox(height: 40.0, child: CircleAvatar()),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "@Tyla",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: " Writes someting",
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
