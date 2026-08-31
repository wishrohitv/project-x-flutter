import 'package:flutter/material.dart';

class PostWidgetButton extends StatelessWidget {
  final bool isTrue;
  final int counts;
  final IconData icon;
  final IconData fillIcon;
  final Function(bool isTrue) onPressed;
  const PostWidgetButton({
    super.key,
    required this.isTrue,
    required this.counts,
    required this.onPressed,
    required this.icon,
    required this.fillIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => onPressed(isTrue),
          icon: Icon(
            !isTrue ? icon : fillIcon,
            color: !isTrue ? null : Theme.of(context).primaryColor,
          ),
        ),
        counts != 0 ? Text(counts.toString()) : Container(),
      ],
    );
  }
}
