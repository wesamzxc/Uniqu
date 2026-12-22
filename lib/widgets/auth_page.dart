import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import 'listing_header.dart';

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
  const AuthHeader({super.key, this.showAppearance = false});
  final bool showAppearance;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppHeader(
        showAppearance: showAppearance,
        showMenu:
            !showAppearance &&
            BackendScope.maybeOf(context)?.account?.verified == true,
      ),
      const ListingHeaderDivider(),
    ],
  );
}
