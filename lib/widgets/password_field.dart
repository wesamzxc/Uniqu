import 'package:flutter/material.dart';

import '../core/appearance.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.decoration,
    this.controller,
    this.style,
    this.onChanged,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final InputDecoration decoration;
  final TextEditingController? controller;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      style: widget.style,
      obscureText: _hidden,
      obscuringCharacter: '*',
      keyboardType: TextInputType.visiblePassword,
      enableSuggestions: false,
      autocorrect: false,
      onChanged: widget.onChanged,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      decoration: widget.decoration.copyWith(
        suffixIcon: IconButton(
          tooltip: _hidden ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
          color: widget.decoration.suffixIconColor ?? context.heading,
          iconSize: 22,
          icon: Icon(
            _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}
