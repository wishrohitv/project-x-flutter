import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// A labelled [TextFormField] for the auth forms. With [obscureText] it gets
/// a show/hide toggle whose state survives rebuilds.
class CTextfield extends StatefulWidget {
  const CTextfield({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.validator,
    this.obscureText = false,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.autofocus = false,
    this.onChanged,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;

  /// Shown above the field.
  final String label;
  final String? hintText;
  final FormFieldValidator<String>? validator;

  /// Hides the text and adds a show/hide toggle. Use it for passwords.
  final bool obscureText;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  /// Set to false for usernames, emails and codes. Also turns off
  /// suggestions.
  final bool autocorrect;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<CTextfield> createState() => _CTextfieldState();
}

class _CTextfieldState extends State<CTextfield> {
  late bool _obscured = widget.obscureText;

  // The toggle never takes focus: tapping it keeps the keyboard open, and
  // "next" on the keyboard moves to the next field instead of the toggle.
  final _toggleFocus = FocusNode(canRequestFocus: false);

  @override
  void didUpdateWidget(CTextfield oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
  }

  @override
  void dispose() {
    _toggleFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          validator: widget.validator,
          obscureText: _obscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          inputFormatters: widget.inputFormatters,
          textCapitalization: widget.textCapitalization,
          autocorrect: widget.autocorrect && !widget.obscureText,
          enableSuggestions: widget.autocorrect && !widget.obscureText,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          decoration: InputDecoration(
            hintText: widget.hintText,
            errorMaxLines: 3,
            suffixIcon: widget.obscureText
                ? IconButton(
                    focusNode: _toggleFocus,
                    tooltip: _obscured ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscured = !_obscured),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
