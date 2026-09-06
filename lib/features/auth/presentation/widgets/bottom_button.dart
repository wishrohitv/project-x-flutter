import 'package:flutter/material.dart';

class BottomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isSelected;
  const BottomButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Icon(
          icon,
          size: 30.0,
          fontWeight: FontWeight.w600,
          color: isSelected
              ? Theme.of(context).primaryColor
              : Theme.of(context).hintColor,
        ),
      ),
    );
  }
}
