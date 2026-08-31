import 'package:flutter/material.dart';
import 'package:memer_in/features/auth/presentation/widgets/c_button.dart';
import 'package:memer_in/features/auth/presentation/widgets/c_textfield.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String email;
  const OtpVerifyScreen({super.key, required this.email});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final List<Map<TextEditingController, FocusNode>> _otpTextEditingControllers =
      List.generate(6, (index) => {TextEditingController(): FocusNode()});
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _otpTextEditingControllers.forEach((element) {
      element.keys.first.dispose();
      element.values.first.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 10.0,
          children: [
            SizedBox(height: 40.0),
            Text(
              "Enter OTP code",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              "Check your email for the OTP code and enter it here",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            SizedBox(height: 20.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _otpTextEditingControllers
                  .map(
                    (controller) => SizedBox(
                      width: 50.0,
                      child: CTextfield(
                        textAlign: TextAlign.center,
                        textEditingController: controller.keys.first,
                        focusNode: controller.values.first,
                        hintText: "",
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        textStyle: TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.bold,
                        ),
                        onChanged: (value) {
                          if (value.isEmpty) {
                            controller.values.first.previousFocus();
                          } else {
                            controller.values.first.nextFocus();
                          }
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 20.0),
            CButton(text: "Verify OTP", onPressed: () {}),
            SizedBox(height: 20.0),
            Text.rich(
              TextSpan(
                text: "Didn't receive the OTP? ",
                children: [
                  TextSpan(
                    text: "Resend OTP",
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
