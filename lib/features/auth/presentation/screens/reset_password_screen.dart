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
import '../widgets/c_textfield.dart';

/// Sets a new password with the code from the forgot password screen.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.user});

  /// The username or email address the code was sent for.
  final String user;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  var _autovalidateMode = AutovalidateMode.disabled;
  String? _error;

  String get _identifier => widget.user.trim();

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state.isLoading(AuthAction.passwordResetSubmit)) return;
    final isValid = _formKey.currentState!.validate();
    setState(() {
      _error = null;
      if (!isValid) _autovalidateMode = AutovalidateMode.onUserInteraction;
    });
    if (!isValid) return;
    bloc.add(
      AuthPasswordResetSubmitted(
        identifier: _identifier,
        otp: _codeController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
      ),
    );
  }

  /// Back to the forgot password screen, which opened this one. Opened from
  /// a link, there's nothing to pop.
  void _requestNewCode() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.forgotPassword);
    }
  }

  void _onAuthState(BuildContext context, AuthState state) {
    switch (state) {
      case AuthFailure(action: AuthAction.passwordResetSubmit, :final message):
        setState(() => _error = message);
      case AuthPasswordUpdated(:final identifier):
        showAppSnackBar('Password updated. Log in with your new password.');
        context.go(
          Routes.loginWith(
            username: identifier.contains('@') ? null : identifier,
          ),
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthBloc bloc) => bloc.state.isLoading(AuthAction.passwordResetSubmit),
    );
    final identifier = _identifier;

    if (identifier.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: MessageView(
          icon: LucideIcons.mailX,
          message: 'This reset link is incomplete. Request a new code.',
          actionLabel: 'Request a code',
          onAction: () => context.go(Routes.forgotPassword),
        ),
      );
    }

    final account = identifier.contains('@') ? identifier : '@$identifier';
    return Scaffold(
      appBar: AppBar(),
      body: BlocListener<AuthBloc, AuthState>(
        listener: _onAuthState,
        child: AuthLayout(
          children: [
            AuthHeader(
              showMascot: true,
              title: 'Choose a new password',
              subtitle:
                  'Enter the code we emailed for $account, then choose a new '
                  'password.',
            ),
            const SizedBox(height: 32),
            Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CTextfield(
                    controller: _codeController,
                    label: 'Code',
                    hintText: '6-digit code',
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(Validators.otpLength),
                    ],
                    autocorrect: false,
                    autofocus: true,
                    validator: Validators.otp,
                  ),
                  const SizedBox(height: 16),
                  CTextfield(
                    controller: _passwordController,
                    label: 'New password',
                    hintText:
                        'At least ${Validators.passwordMinLength} characters',
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: Validators.newPassword,
                  ),
                  const SizedBox(height: 16),
                  CTextfield(
                    controller: _confirmPasswordController,
                    label: 'Confirm new password',
                    hintText: 'Type your new password again',
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (value) => Validators.confirmPassword(
                      value,
                      _passwordController.text,
                    ),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            AuthErrorText(_error),
            const SizedBox(height: 24),
            CButton(
              text: 'Update password',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: _requestNewCode,
                child: const Text('Request a new code'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
