import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/config.dart';
import '../../../../core/shared/utils/app_snackbar.dart';

/// "By continuing you agree to the Terms and Conditions." The link opens
/// [Config.termsUrl], or explains that the page isn't available yet.
class TermConditionLink extends StatefulWidget {
  const TermConditionLink({super.key});

  @override
  State<TermConditionLink> createState() => _TermConditionLinkState();
}

class _TermConditionLinkState extends State<TermConditionLink> {
  late final TapGestureRecognizer _linkRecognizer = TapGestureRecognizer()
    ..onTap = _openTerms;

  @override
  void dispose() {
    _linkRecognizer.dispose();
    super.dispose();
  }

  Future<void> _openTerms() async {
    final url = Config.termsUrl;
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      await _showUnavailable();
      return;
    }
    bool opened;
    try {
      opened = await launchUrl(uri);
    } catch (error) {
      debugPrint('Could not open the terms page: $error');
      opened = false;
    }
    if (!opened) {
      showAppSnackBar("Couldn't open the terms page.", isError: true);
    }
  }

  Future<void> _showUnavailable() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Terms and Conditions'),
        content: const Text("The terms page isn't available yet."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        text: 'By continuing you agree to the ',
        children: [
          TextSpan(
            text: 'Terms and Conditions',
            recognizer: _linkRecognizer,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall,
    );
  }
}
