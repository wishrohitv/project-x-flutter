import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/c_button.dart';
import '../widgets/c_textfield.dart';

/// Asks for a password reset code, then opens the reset screen.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  var _autovalidateMode = AutovalidateMode.disabled;
  String? _error;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state.isLoading(AuthAction.passwordResetRequest)) return;
    final isValid = _formKey.currentState!.validate();
    setState(() {
      _error = null;
      if (!isValid) _autovalidateMode = AutovalidateMode.onUserInteraction;
    });
    if (!isValid) return;
    bloc.add(
      AuthPasswordResetRequested(identifier: _identifierController.text.trim()),
    );
  }

  void _onAuthState(BuildContext context, AuthState state) {
    switch (state) {
      case AuthFailure(action: AuthAction.passwordResetRequest, :final message):
        setState(() => _error = message);
      case AuthResetCodeSent(:final identifier):
        context.push(Routes.resetPasswordFor(identifier));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthBloc bloc) => bloc.state.isLoading(AuthAction.passwordResetRequest),
    );
    return Scaffold(
      appBar: AppBar(),
      body: BlocListener<AuthBloc, AuthState>(
        listener: _onAuthState,
        child: AuthLayout(
          children: [
            const AuthHeader(
              showMascot: true,
              title: 'Forgot your password?',
              subtitle:
                  "Enter your username or email. We'll email you a code to "
                  'reset your password.',
            ),
            const SizedBox(height: 32),
            Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: CTextfield(
                controller: _identifierController,
                label: 'Username or email',
                hintText: 'Your username or email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                autocorrect: false,
                autofocus: true,
                validator: Validators.usernameOrEmail,
                onFieldSubmitted: (_) => _submit(),
              ),
            ),
            AuthErrorText(_error),
            const SizedBox(height: 24),
            CButton(
              text: 'Send code',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                // The login screen opens this one, so going back keeps its
                // `from` parameter. Opened from a link, there's nothing to pop.
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go(Routes.login),
                child: const Text('Back to login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
