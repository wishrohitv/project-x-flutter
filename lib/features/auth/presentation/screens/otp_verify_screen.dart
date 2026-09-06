import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/c_button.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String userIdOrUsername;

  const OtpVerifyScreen({super.key, required this.userIdOrUsername});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  late Map<String, dynamic> userIdOrUsername;

  int otpBoxLenth = 6;
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _verifyOtp() {
    final otp = _otpControllers.map((e) => e.text).join('');
    if (otp.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the 4-digit OTP')),
      );
      return;
    }
    context.read<AuthBloc>().add(AuthOtpVerifyEvent(userIdOrUsername, otp));
  }

  @override
  void initState() {
    assert(
      widget.userIdOrUsername.isNotEmpty,
      'userId or username cannot be null',
    );
    userIdOrUsername = int.tryParse(widget.userIdOrUsername) != null
        ? {"user_id": int.parse(widget.userIdOrUsername)}
        : {"username": widget.userIdOrUsername};
    context.read<AuthBloc>().add(AuthOtpGenerateEvent(userIdOrUsername));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccessState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.success)));
              if (state.success == 'OTP verified successfully') {
                context.go(Routes.login);
              }
            } else if (state is AuthFailureState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error)));
            }
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Verify OTP",
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(
                "Begin your journey with us",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              SizedBox(height: 20.0),
              Text(
                'Enter the 4-digit OTP sent to your email',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.84,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  spacing: 3.0,
                  children: List.generate(
                    6,
                    (index) => _OtpTextField(
                      controller: _otpControllers[index],
                      focusNode: _otpFocusNodes[index],
                      nextFocusNode: index < 5
                          ? _otpFocusNodes[index + 1]
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  return CButton(
                    text: 'Verify',
                    isLoading: state is AuthLoadingState,
                    onPressed: _verifyOtp,
                  );
                },
              ),
              TextButton(
                onPressed: () {
                  context.read<AuthBloc>().add(
                    AuthOtpGenerateEvent(userIdOrUsername),
                  );
                },
                child: const Text('Resend OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocusNode;

  const _OtpTextField({
    required this.controller,
    required this.focusNode,
    this.nextFocusNode,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineLarge,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 1,
        decoration: InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          if (value.length == 1) {
            if (nextFocusNode != null) {
              FocusScope.of(context).requestFocus(nextFocusNode);
            } else {
              focusNode.unfocus();
            }
          }
        },
      ),
    );
  }
}
