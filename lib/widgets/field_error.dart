import 'package:flutter/material.dart';

import '../core/appearance.dart';

class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key, this.size = 13}) : listing = false;
  const FieldError.listing(this.message, {super.key})
    : size = 13,
      listing = true;

  final String message;
  final double size;
  final bool listing;

  @override
  Widget build(BuildContext context) => Text(
    message,
    textAlign: listing ? TextAlign.start : null,
    style: TextStyle(
      color: context.colors.error,
      fontSize: size,
      fontFamily: 'UniquTajawal',
      fontWeight: listing ? FontWeight.w400 : FontWeight.w700,
      height: listing ? 1.4 : null,
    ),
  );
}
