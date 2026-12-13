import 'package:flutter/material.dart';

import 'uniqu_wordmark.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    this.header = const AuthHeader(),
    required this.children,
    this.footer,
  });

  final AuthHeader header;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF4F7F0),
    body: SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            header,
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    ),
  );
}

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    this.color = const Color(0xFF21452D),
    this.logoSize = 30,
  });

  final Color color;
  final double logoSize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: UniquWordmark(color: color, size: logoSize),
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: const Color(0xFFD2DBCD)),
      ],
    ),
  );
}
