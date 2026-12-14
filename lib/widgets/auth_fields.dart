import 'package:flutter/material.dart';

import '../core/appearance.dart';
import 'password_field.dart';

TextStyle authInputStyle(BuildContext context, {bool recovery = false}) =>
    TextStyle(
      color: context.colors.onSurface,
      fontSize: recovery ? 16 : 15,
      fontFamily: 'UniquTajawal',
    );

InputDecoration authInputDecoration(
  BuildContext context,
  String hint, {
  bool recovery = false,
}) {
  final radius = BorderRadius.circular(recovery ? 10 : 14);
  return InputDecoration(
    hintText: hint,
    hintStyle: authInputStyle(context, recovery: recovery).copyWith(
      color: context.colors.onSurfaceVariant,
      fontWeight: FontWeight.w400,
    ),
    filled: true,
    fillColor: context.colors.surface,
    contentPadding: recovery
        ? const EdgeInsets.all(14)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    enabledBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: context.colors.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(
        color: context.colors.primaryContainer,
        width: 1.5,
      ),
    ),
  );
}

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.label, {super.key, this.recovery = false});
  final bool recovery;

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: TextStyle(
      color: recovery
          ? context.colors.onSurfaceVariant
          : context.colors.onSurface,
      fontSize: recovery ? 13 : 14,
      fontFamily: 'UniquTajawal',
      fontWeight: FontWeight.w700,
    ),
  );
}

class UniversityEmailField extends StatelessWidget {
  const UniversityEmailField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.recovery = false,
  });
  final bool recovery;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AuthFieldLabel('البريد الجامعي', recovery: recovery),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        onChanged: onChanged,
        style: authInputStyle(context, recovery: recovery),
        decoration: authInputDecoration(
          context,
          recovery ? 'بريدك الجامعي' : 'بريدك الجامعي في جامعة أم القرى',
          recovery: recovery,
        ),
      ),
    ],
  );
}

class AuthPasswordField extends StatelessWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hint,
    this.label = 'كلمة المرور',
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AuthFieldLabel(label),
      const SizedBox(height: 8),
      PasswordField(
        controller: controller,
        onChanged: onChanged,
        style: authInputStyle(context),
        decoration: authInputDecoration(context, hint),
      ),
    ],
  );
}
