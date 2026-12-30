import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../widgets/term_condition_link.dart';

/// Log in with a username or email address and a password.
///
/// It never navigates after a successful login: the router follows
/// AppUserCubit and moves on to the `from` query parameter or home.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialUsername});

  /// Prefills the username field, for example after signing up.
  final String? initialUsername;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _identifierController = TextEditingController(
    text: widget.initialUsername,
  );
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  var _autovalidateMode = AutovalidateMode.disabled;
  String? _error;

  bool get _hasInitialUsername => widget.initialUsername?.isNotEmpty ?? false;

  @override
  void didUpdateWidget(LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The router reuses this screen when only the query string changes, for
    // example after a password reset.
    final username = widget.initialUsername;
    if (username != null &&
        username.isNotEmpty &&
        username != oldWidget.initialUsername) {
      _identifierController.text = username;
      _passwordController.clear();
      _error = null;
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state.isLoading(AuthAction.login)) return;
    final isValid = _formKey.currentState!.validate();
    setState(() {
      _error = null;
      if (!isValid) _autovalidateMode = AutovalidateMode.onUserInteraction;
    });
    if (!isValid) return;
    bloc.add(
      AuthLoginRequested(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  void _onIdentifierSubmitted(String _) {
    if (_passwordController.text.isEmpty) {
      _passwordFocus.requestFocus();
    } else {
      _submit();
    }
  }

  void _onAuthState(BuildContext context, AuthState state) {
    switch (state) {
      case AuthFailure(action: AuthAction.login, :final message):
        setState(() => _error = message);
      case AuthVerificationRequired(:final userId, :final username):
        final from = GoRouterState.of(context).uri.queryParameters['from'];
        context.push(
          Routes.otpFor(userId: userId, username: username, from: from),
        );
      case AuthSignedIn():
        // Lets the browser or password manager offer to save the login.
        TextInput.finishAutofillContext();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthBloc bloc) => bloc.state.isLoading(AuthAction.login),
    );
    return Scaffold(
      appBar: AppBar(),
      body: BlocListener<AuthBloc, AuthState>(
        listener: _onAuthState,
        child: AuthLayout(
          children: [
            const AuthHeader(
              title: 'Welcome back',
              subtitle: 'Log in to post, reply and save memes.',
            ),
            const SizedBox(height: 32),
            AutofillGroup(
              // Only a successful login asks to save the password.
              onDisposeAction: AutofillContextAction.cancel,
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CTextfield(
                      controller: _identifierController,
                      label: 'Username or email',
                      hintText: 'Your username or email',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.username,
                        AutofillHints.email,
                      ],
                      autocorrect: false,
                      validator: Validators.usernameOrEmail,
                      onFieldSubmitted: _onIdentifierSubmitted,
                    ),
                    const SizedBox(height: 16),
                    CTextfield(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      label: 'Password',
                      hintText: 'Your password',
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      // With the username filled in, the password is next.
                      autofocus: _hasInitialUsername,
                      validator: Validators.loginPassword,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => context.push(Routes.forgotPassword),
                child: const Text('Forgot password?'),
              ),
            ),
            AuthErrorText(_error),
            const SizedBox(height: 16),
            CButton(text: 'Log in', isLoading: isLoading, onPressed: _submit),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  "Don't have an account?",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: () => context.push(Routes.signup),
                  child: const Text('Create an account'),
                ),
              ],
            ),
            Center(
              child: TextButton(
                onPressed: () => context.go(Routes.home),
                child: const Text('Continue without an account'),
              ),
            ),
            const SizedBox(height: 16),
            const TermConditionLink(),
          ],
        ),
      ),
    );
  }
}
