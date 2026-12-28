import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/c_button.dart';
import '../widgets/c_textfield.dart';
import '../widgets/login_with_provider.dart';
import '../widgets/term_condition_link.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailTextEditingController =
      TextEditingController();
  final TextEditingController _passwordTextEditingController =
      TextEditingController();

  @override
  void dispose() {
    super.dispose();
    _emailTextEditingController.dispose();
    _passwordTextEditingController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () {
              context.go(Routes.tabHome);
            },
            child: Text("Skip"),
          ),
        ],
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) async {
          if (state is AuthFailureState) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));

            if (state.error == "Account is not verified") {
              context.go(
                Routes.otp,
                extra: _emailTextEditingController.text
                    .trim(), // username since we are explicitily asking for username
              );
            }
          }
          if (state is AuthSuccessState) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.success)));
            if (mounted) {
              context.go(Routes.tabHome);
            }
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                spacing: 10.0,
                children: [
                  Text(
                    "Welcome back",
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  Text(
                    "Engage with people and do shitposting",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  SizedBox(height: 20.0),
                  Row(
                    children: [
                      Text(
                        "Username",
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  CTextfield(
                    keyboardType: TextInputType.emailAddress,
                    textEditingController: _emailTextEditingController,
                    hintText: "Enter username",
                  ),
                  Row(
                    children: [
                      Text(
                        "Password",
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  CTextfield(
                    keyboardType: TextInputType.visiblePassword,
                    textEditingController: _passwordTextEditingController,
                    hintText: "Enter password",
                    isObscure: true,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "Forgot password",
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                      ),
                    ],
                  ),

                  CButton(
                    text: "Log in",
                    isLoading: state is AuthLoadingState,
                    onPressed: () {
                      context.read<AuthBloc>().add(
                        AuthLoginRequestedEvent(
                          _emailTextEditingController.text.trim(),
                          _passwordTextEditingController.text.trim(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 12.0),
                  Text.rich(
                    textAlign: TextAlign.center,
                    TextSpan(
                      text: "Don't have account ah? ",
                      children: [
                        TextSpan(
                          text: "Create new account",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              context.push(Routes.signup);
                            },
                        ),
                      ],
                    ),
                  ),
                  Text("Or", style: Theme.of(context).textTheme.headlineSmall),
                  LoginWithProvider(),
                  SizedBox(height: 30.0),
                  TermConditionLink(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
