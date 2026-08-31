import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void showShareOption(BuildContext context, AnimationController animationCotroller) {
  showModalBottomSheet(
    context: context,
    builder: (context) => BottomSheet(
      animationController: animationCotroller,
      showDragHandle: true,
      onClosing: () {},
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 100.0,
              width: double.infinity,
              child: ListView(
                padding: const EdgeInsets.only(left: 20.0),
                scrollDirection: Axis.horizontal,
                children: [
                  ActionIconButton(
                    icon: LucideIcons.link,
                    onPressed: () {},
                    text: "Copy link",
                  ),
                  ActionIconButton(
                    icon: Icons.discord,
                    onPressed: () {},
                    text: "Discord",
                  ),
                  ActionIconButton(
                    icon: Icons.snapchat,
                    onPressed: () {},
                    text: "Snapcht",
                  ),
                  ActionIconButton(
                    icon: Icons.facebook,
                    onPressed: () {},
                    text: "Facebook",
                  ),
                  ActionIconButton(
                    icon: LucideIcons.lightbulb,
                    onPressed: () {},
                    text: "Google keep",
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.0),
          ],
        ),
      ),
    ),
  );
}

class ActionIconButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onPressed;
  const ActionIconButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 50.0,
            width: 50.0,
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blueGrey),
              borderRadius: BorderRadius.circular(50.0),
            ),
            child: FittedBox(child: Icon(icon)),
          ),
          Text(text, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
