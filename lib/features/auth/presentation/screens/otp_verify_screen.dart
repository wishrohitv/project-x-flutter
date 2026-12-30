import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../../../core/shared/utils/validators.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/c_button.dart';

/// Verifies an email address with the 6-digit code the backend emails.
///
/// Opened after signup (the user logs in next) or after logging in to an
/// unverified account (the user is signed in as soon as the code is right,
/// and the router moves on).
class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({
    super.key,
    required this.userId,
    this.username,
    this.from,
  });

  /// From the signup or login response.
  final int userId;
  final String? username;

  /// Where to go after signing in. Handed on to the login screen.
  final String? from;

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  /// The backend sends at most 3 codes per 30 seconds per user.
  static const _resendDelay = Duration(seconds: 30);

  final _codeController = TextEditingController();
  final _codeFocus = FocusNode();
  Timer? _countdown;
  int _secondsLeft = 0;
  bool _confirmNextCode = false;
  String? _error;

  bool get _hasUser => widget.userId > 0;

  @override
  void initState() {
    super.initState();
    // Once per screen, not per build: codes are rate limited.
    if (_hasUser) _requestCode();
  }

  @override
  void didUpdateWidget(OtpVerifyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The router reuses this screen when only the query string changes.
    if (widget.userId == oldWidget.userId) return;
    _codeController.clear();
    _error = null;
    _confirmNextCode = false;
    if (_hasUser) {
      _requestCode();
    } else {
      _countdown?.cancel();
      _secondsLeft = 0;
    }
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _codeController.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  /// Asks for a code and keeps "Resend code" disabled for [_resendDelay],
  /// even when the request fails, so retries don't run into the rate limit.
  void _requestCode() {
    context.read<AuthBloc>().add(AuthOtpRequested(userId: widget.userId));
    _countdown?.cancel();
    _secondsLeft = _resendDelay.inSeconds;
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  void _resend() {
    _requestCode();
    setState(() {
      _error = null;
      _confirmNextCode = true;
    });
  }

  void _onCodeChanged(String code) {
    if (_error != null) setState(() => _error = null);
    if (code.length == Validators.otpLength) _submit();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state.isLoading(AuthAction.otpSubmit)) return;
    final code = _codeController.text.trim();
    final invalid = Validators.otp(code);
    setState(() => _error = invalid);
    if (invalid != null) return;
    bloc.add(AuthOtpSubmitted(userId: widget.userId, otp: code));
  }

  void _onAuthState(BuildContext context, AuthState state) {
    switch (state) {
      case AuthCodeSent(:final userId) when userId == widget.userId:
        if (_confirmNextCode) {
          _confirmNextCode = false;
          showAppSnackBar('We sent you a new code.');
        }
      case AuthFailure(action: AuthAction.otpRequest, :final message):
        _confirmNextCode = false;
        setState(() => _error = message);
      case AuthFailure(action: AuthAction.otpSubmit, :final message):
        setState(() => _error = message);
        // Select the wrong code so typing replaces it.
        _codeController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _codeController.text.length,
        );
        _codeFocus.requestFocus();
      case AuthEmailVerified(:final userId) when userId == widget.userId:
        showAppSnackBar('Email verified. Log in to continue.');
        context.go(
          Routes.loginWith(username: widget.username, from: widget.from),
        );
      default:
        // AuthSignedIn: the router leaves this screen by itself.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVerifying = context.select(
      (AuthBloc bloc) => bloc.state.isLoading(AuthAction.otpSubmit),
    );
    final isSending = context.select(
      (AuthBloc bloc) => bloc.state.isLoading(AuthAction.otpRequest),
    );

    if (!_hasUser) {
      return Scaffold(
        appBar: AppBar(),
        body: MessageView(
          icon: LucideIcons.mailX,
          message:
              'This verification link is incomplete. Log in to get a new code.',
          actionLabel: 'Go to login',
          onAction: () => context.go(Routes.loginWith(from: widget.from)),
        ),
      );
    }

    final username = widget.username;
    final sentTo = username == null || username.isEmpty
        ? 'your email'
        : 'the email for @$username';
    final canResend = _secondsLeft <= 0 && !isSending && !isVerifying;

    return Scaffold(
      appBar: AppBar(),
      body: BlocListener<AuthBloc, AuthState>(
        listener: _onAuthState,
        child: AuthLayout(
          children: [
            AuthHeader(
              showMascot: true,
              title: 'Check your email',
              subtitle:
                  'Enter the 6-digit code we sent to $sentTo. '
                  'It expires in 10 minutes.',
            ),
            const SizedBox(height: 32),
            Center(
              child: SizedBox(
                width: 280,
                // One field, so pasting a whole code works.
                child: TextField(
                  controller: _codeController,
                  focusNode: _codeFocus,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  autocorrect: false,
                  enableSuggestions: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(Validators.otpLength),
                  ],
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(letterSpacing: 12),
                  decoration: const InputDecoration(hintText: '000000'),
                  onChanged: _onCodeChanged,
                  onSubmitted: (_) => _submit(),
                ),
              ),
            ),
            AuthErrorText(_error),
            const SizedBox(height: 24),
            CButton(text: 'Verify', isLoading: isVerifying, onPressed: _submit),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: canResend ? _resend : null,
                child: Text(
                  _secondsLeft > 0
                      ? 'Resend code in ${_secondsLeft}s'
                      : 'Resend code',
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () =>
                    context.go(Routes.loginWith(from: widget.from)),
                child: const Text('Wrong email? Start over'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
