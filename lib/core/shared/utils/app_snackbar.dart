import 'package:flutter/material.dart';

/// Messenger attached to the root MaterialApp, so messages can be shown from
/// anywhere, including after the screen that triggered them was closed.
final GlobalKey<ScaffoldMessengerState> rootMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showAppSnackBar(String message, {bool isError = false}) {
  final messenger = rootMessengerKey.currentState;
  if (messenger == null) return;
  final context = rootMessengerKey.currentContext;
  final colors = context == null ? null : Theme.of(context).colorScheme;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colors?.error : null,
      ),
    );
}
