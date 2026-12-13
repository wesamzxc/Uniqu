import 'package:flutter/material.dart';

const authInputStyle = TextStyle(
  color: Colors.black,
  fontSize: 15,
  fontFamily: 'Tajawal',
);

InputDecoration authInputDecoration(String hint) {
  final radius = BorderRadius.circular(14);
  return InputDecoration(
    hintText: hint,
    hintStyle: authInputStyle.copyWith(
      color: const Color(0xFF68756F),
      fontWeight: FontWeight.w400,
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    enabledBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: Color(0xFFD9E0D8)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: Color(0xFF384638), width: 1.5),
    ),
  );
}

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: Colors.black,
      fontSize: 14,
      fontFamily: 'Tajawal',
      fontWeight: FontWeight.w700,
    ),
  );
}
