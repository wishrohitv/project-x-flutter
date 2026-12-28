import 'package:flutter/material.dart';

class CIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  const CIconButton({super.key, required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          const Color.fromARGB(84, 4, 0, 0),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}
