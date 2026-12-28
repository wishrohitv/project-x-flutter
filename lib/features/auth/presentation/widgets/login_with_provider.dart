import 'package:flutter/material.dart';

class LoginWithProvider extends StatelessWidget {
  const LoginWithProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () {},
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/icons/google.png", height: 20.0, width: 20.0),
              SizedBox(width: 10.0),
              Text(
                "Continue with google",
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () {},
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/icons/twitter.png",
                height: 20.0,
                width: 20.0,
              ),
              SizedBox(width: 10.0),
              Text(
                "Continue with X",
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
