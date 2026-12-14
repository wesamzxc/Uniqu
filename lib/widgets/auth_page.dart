import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import 'appearance_controls.dart';
import 'hamburger_menu.dart';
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
    backgroundColor: context.canvasColor,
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
    this.logoSize = 30,
    this.showAppearance = false,
  });

  final double logoSize;
  final bool showAppearance;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
    child: Column(
      children: [
        Row(
          children: [
            if (showAppearance)
              UniquWordmark(size: logoSize)
            else if (BackendScope.maybeOf(context)?.account?.verified == true)
              Builder(
                builder: (anchor) => IconButton(
                  tooltip: 'فتح القائمة',
                  onPressed: () => HamburgerMenu.show(anchor),
                  icon: Icon(Icons.menu, color: context.heading),
                ),
              ),
            const Spacer(),
            if (showAppearance)
              const AppearanceButton()
            else
              UniquWordmark(size: logoSize),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: context.colors.outline),
      ],
    ),
  );
}
