import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../router/routes.dart';

/// Goes back, or to the home feed when there's nothing to go back to (for
/// example after opening a shared link or refreshing the browser).
void goBackOrHome(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.home);
  }
}

/// The back arrow used by every screen opened on top of the tabs, so the
/// top-left corner looks and behaves the same everywhere.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BackButton(onPressed: () => goBackOrHome(context));
  }
}
