import 'package:flutter/material.dart';

class CButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  const CButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onPressed,
      borderRadius: BorderRadius.circular(20.0),
      child: Ink(
        height: 50.0,
        padding: EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isLoading
              ? Theme.of(context).primaryColor.withAlpha(128)
              : Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isLoading
                ? SizedBox(
                    width: 21.0,
                    height: 21.0,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Text(
                    text,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.white),
                  ),
          ],
        ),
      ),
    );
  }
}
