import 'package:flutter/material.dart';

class UniquWordmark extends StatelessWidget {
  const UniquWordmark({
    super.key,
    this.color = const Color(0xFF21452D),
    this.size = 30,
    this.fontFamily = 'Inter',
    this.height,
    this.textScaler,
    this.textAlign,
  });

  final Color color;
  final double size;
  final String fontFamily;
  final double? height;
  final TextScaler? textScaler;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    'Uniqu',
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    textAlign: textAlign,
    style: TextStyle(
      color: color,
      fontSize: size,
      fontFamily: fontFamily,
      fontWeight: FontWeight.w700,
      height: height,
    ),
  );
}
