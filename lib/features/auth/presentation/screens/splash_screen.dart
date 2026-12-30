import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';

/// Shown while the startup session check runs. When the check can't reach
/// the server it shows the reason and a retry button.
///
/// The app sends [AuthStarted] at launch; this screen only sends it again
/// on retry. The router leaves this screen once AppUserCubit has a verdict.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final failure = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        AuthStartupFailure(:final message) => message,
        _ => null,
      },
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AuthLayout.maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AuthMascot(size: 120),
                  const SizedBox(height: 32),
                  if (failure == null)
                    const CircularProgressIndicator()
                  else ...[
                    Text(
                      failure,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          context.read<AuthBloc>().add(const AuthStarted()),
                      child: const Text('Try again'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
