import 'package:flutter/material.dart';

class CTextfield extends StatelessWidget {
  final TextEditingController textEditingController;
  final FocusNode? focusNode;
  final String hintText;
  final bool isObscure;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final int? maxLength;
  final TextStyle? textStyle;
  final Function(String value)? onChanged;
  const CTextfield({
    super.key,
    required this.textEditingController,
    required this.hintText,
    this.isObscure = false,
    this.textAlign = TextAlign.start,
    this.focusNode,
    this.keyboardType,
    this.maxLength,
    this.textStyle,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    bool _isObscure = isObscure;
    return StatefulBuilder(
      builder: (context, setState) {
        return TextField(
          onChanged: onChanged,
          style: textStyle,
          focusNode: focusNode,
          textAlign: textAlign,
          obscureText: _isObscure,
          controller: textEditingController,
          keyboardType: keyboardType,
          maxLength: maxLength,
          decoration: InputDecoration(
            counterText: '',
            hintText: hintText,
            suffixIcon: isObscure
                ? IconButton(
                    onPressed: () => setState(() {
                      _isObscure = _isObscure ? false : true;
                    }),
                    icon: Icon(
                      _isObscure ? Icons.visibility : Icons.visibility_off,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}
