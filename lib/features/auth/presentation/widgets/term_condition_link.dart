import 'package:flutter/material.dart';

class TermConditionLink extends StatelessWidget {
  const TermConditionLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      textAlign: TextAlign.center,
      TextSpan(
        children: [
          TextSpan(text: "By using this app, you agree to our "),
          TextSpan(
            text: "Terms and Conditions",
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
