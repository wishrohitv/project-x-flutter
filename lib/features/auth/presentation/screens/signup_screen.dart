import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:memer_in/features/auth/bloc/auth_bloc.dart';
import 'package:memer_in/features/auth/presentation/screens/otp_verify_screen.dart';
import 'package:memer_in/features/auth/presentation/widgets/c_button.dart';
import 'package:memer_in/features/auth/presentation/widgets/c_textfield.dart';
import 'package:memer_in/features/auth/presentation/widgets/login_with_provider.dart';
import 'package:memer_in/features/auth/presentation/widgets/term_condition_link.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameTextEditingController =
      TextEditingController();
  final TextEditingController _usernameTextEditingController =
      TextEditingController();
  final TextEditingController _emailTextEditingController =
      TextEditingController();
  final TextEditingController _password1TextEditingController =
      TextEditingController();
  final TextEditingController _password2TextEditingController =
      TextEditingController();

  @override
  void dispose() {
    super.dispose();
    _nameTextEditingController.dispose();
    _usernameTextEditingController.dispose();
    _emailTextEditingController.dispose();
    _password1TextEditingController.dispose();
    _password2TextEditingController.dispose();
    _pageController.dispose();
  }

  int currentForm = 1;
  bool canPop = true;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (currentForm != 1) {
          setState(() {
            currentForm = 1;
            canPop = true;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(),
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) async {
            if (mounted) return;
            if (state is AuthFailureState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error)));
            }
            if (state is AuthSuccessState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.success)));
              await Future.delayed(Duration(seconds: 2), () {
                Navigator.pop(context);
              });
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 10.0,
                  children: [
                    Text(
                      "Sign up Account",
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Text(
                      "Begin your journey with us",
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    SizedBox(height: 20.0),
                    currentForm == 1
                        ? FirstForm(
                            emailTextEditingController:
                                _emailTextEditingController,
                            password1TextEditingController:
                                _password1TextEditingController,
                            password2TextEditingController:
                                _password2TextEditingController,
                          )
                        :
                          // Second page
                          SecondForm(
                            nameTextEditingController:
                                _nameTextEditingController,
                            usernameTextEditingController:
                                _usernameTextEditingController,
                          ),

                    CButton(
                      text: currentForm == 1 ? "Continue" : "Sign up",
                      isLoading: state is AuthLoadingState,
                      onPressed: () {
                        if (currentForm == 1) {
                          setState(() {
                            canPop =
                                false; // When back button pressed then prevent from changing screen
                            currentForm = 2;
                          });
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OtpVerifyScreen(
                                email: _emailTextEditingController.text.trim(),
                              ),
                            ),
                          );
                          // context.read<AuthBloc>().add(
                        }
                        //   AuthSignupRequestedEvent(
                        //     name: _nameTextEditingController.text.trim(),
                        //     username: _usernameTextEditingController.text.trim(),
                        //     email: _emailTextEditingController.text.trim(),
                        //     password1: _password1TextEditingController.text.trim(),
                        //     password2: _password2TextEditingController.text.trim(),
                        //   ),
                        // );
                      },
                    ),
                    SizedBox(height: 20.0),
                    Text.rich(
                      TextSpan(
                        text: "Already have an account ah? ",
                        children: [
                          TextSpan(
                            text: "Signup",
                            style: TextStyle(color: Colors.purple),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.pop(context);
                              },
                          ),
                        ],
                      ),
                    ),
                    LoginWithProvider(),
                    SizedBox(height: 30.0),
                    TermConditionLink(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class SecondForm extends StatelessWidget {
  const SecondForm({
    super.key,
    required this._nameTextEditingController,
    required this._usernameTextEditingController,
  });

  final TextEditingController _nameTextEditingController;
  final TextEditingController _usernameTextEditingController;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10.0,
      children: [
        Row(
          children: [
            Text("Your name", style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
        CTextfield(
          textEditingController: _nameTextEditingController,
          hintText: "Name [optional]",
        ),
        Row(
          children: [
            Text(
              "Your username",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        CTextfield(
          textEditingController: _usernameTextEditingController,
          hintText: "username",
        ),
      ],
    );
  }
}

class FirstForm extends StatelessWidget {
  const FirstForm({
    super.key,
    required this._emailTextEditingController,
    required this._password1TextEditingController,
    required this._password2TextEditingController,
  });

  final TextEditingController _emailTextEditingController;
  final TextEditingController _password1TextEditingController;
  final TextEditingController _password2TextEditingController;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10.0,
      children: [
        Row(
          children: [
            Text("Email", style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
        CTextfield(
          textEditingController: _emailTextEditingController,
          hintText: "Email",
        ),
        Row(
          children: [
            Text("Password", style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
        CTextfield(
          textEditingController: _password1TextEditingController,
          hintText: "Password",
          isObscure: true,
        ),
        Row(
          children: [
            Text(
              "Confirm password",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        CTextfield(
          textEditingController: _password2TextEditingController,
          hintText: "Confirm Password",
          isObscure: true,
        ),
      ],
    );
  }
}
