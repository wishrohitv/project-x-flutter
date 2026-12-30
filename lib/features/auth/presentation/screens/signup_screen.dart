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

/// Creates an account, then opens the email verification screen.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static const _countryMaxLength = 40;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _countryController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  var _autovalidateMode = AutovalidateMode.disabled;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _countryController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state.isLoading(AuthAction.signup)) return;
    final isValid = _formKey.currentState!.validate();
    setState(() {
      _error = null;
      if (!isValid) _autovalidateMode = AutovalidateMode.onUserInteraction;
    });
    if (!isValid) return;
    bloc.add(
      AuthSignupRequested(
        name: _optional(_nameController.text),
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
        country: _optional(_countryController.text),
      ),
    );
  }

  static String? _optional(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  void _onAuthState(BuildContext context, AuthState state) {
    switch (state) {
      case AuthFailure(action: AuthAction.signup, :final message):
        setState(() => _error = message);
      case AuthSignedUp(:final userId, :final username):
        // Lets the browser or password manager offer to save the new login.
        TextInput.finishAutofillContext();
        context.go(Routes.otpFor(userId: userId, username: username));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthBloc bloc) => bloc.state.isLoading(AuthAction.signup),
    );
    return Scaffold(
      appBar: AppBar(),
      body: BlocListener<AuthBloc, AuthState>(
        listener: _onAuthState,
        child: AuthLayout(
          children: [
            const AuthHeader(
              title: 'Create your account',
              subtitle: 'Join memer.in and start sharing memes.',
            ),
            const SizedBox(height: 32),
            AutofillGroup(
              // Only a successful signup asks to save the password.
              onDisposeAction: AutofillContextAction.cancel,
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CTextfield(
                      controller: _nameController,
                      label: 'Name (optional)',
                      hintText: 'What should we call you?',
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      validator: Validators.name,
                    ),
                    const SizedBox(height: 16),
                    CTextfield(
                      controller: _usernameController,
                      label: 'Username',
                      hintText: 'Letters, numbers and underscores',
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newUsername],
                      autocorrect: false,
                      validator: Validators.username,
                    ),
                    const SizedBox(height: 16),
                    CTextfield(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'you@example.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    CTextfield(
                      controller: _countryController,
                      label: 'Country (optional)',
                      hintText: 'Where are you from?',
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.countryName],
                      validator: (value) => Validators.maxLength(
                        value?.trim(),
                        _countryMaxLength,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CTextfield(
                      controller: _passwordController,
                      label: 'Password',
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
                      label: 'Confirm password',
                      hintText: 'Type your password again',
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
            ),
            AuthErrorText(_error),
            const SizedBox(height: 24),
            CButton(
              text: 'Create account',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: () => context.go(Routes.login),
                  child: const Text('Log in'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const TermConditionLink(),
          ],
        ),
      ),
    );
  }
}
