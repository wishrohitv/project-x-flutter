import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../cubits/app_user_cubit.dart';
import '../../../router/routes.dart';

/// Asks a guest to log in or sign up.
Future<void> showAuthRequiredSheet(
  BuildContext context, {
  String message = 'Log in to like, repost, reply and save posts.',
}) {
  String? from;
  try {
    from = GoRouterState.of(context).uri.toString();
  } catch (_) {
    // Opened outside a route (for example from the drawer).
  }
  return showModalBottomSheet<void>(
    context: context,
    // Open above the bottom navigation bar, not inside a tab.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final textTheme = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Join memer.in', style: textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(message, style: textTheme.bodyMedium),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.push(Routes.loginWith(from: from));
                },
                child: const Text('Log in'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.push(Routes.signup);
                },
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Returns true when someone is signed in. Otherwise shows the login sheet
/// and returns false.
bool ensureLoggedIn(BuildContext context, {String? message}) {
  if (context.read<AppUserCubit>().isLoggedIn) return true;
  if (message == null) {
    showAuthRequiredSheet(context);
  } else {
    showAuthRequiredSheet(context, message: message);
  }
  return false;
}
