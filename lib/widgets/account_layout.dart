import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import 'hamburger_menu.dart';
import 'uniqu_wordmark.dart';

class AccountLayout extends StatelessWidget {
  const AccountLayout({
    super.key,
    required this.child,
    this.menu = false,
    this.scroll = true,
  });
  final Widget child;
  final bool menu;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: context.canvasColor,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: context.systemBars,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (menu ||
                          BackendScope.maybeOf(context)?.account?.verified ==
                              true)
                        Builder(
                          builder: (ctx) => IconButton(
                            tooltip: 'فتح القائمة',
                            onPressed: () => HamburgerMenu.show(ctx),
                            icon: Icon(Icons.menu, color: context.heading),
                          ),
                        )
                      else
                        const SizedBox(width: 48),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: UniquWordmark(size: 27),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Divider(height: 1, color: context.colors.outline),
                ),
                Expanded(
                  child: scroll
                      ? ListView(
                          padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
                          children: [child],
                        )
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                          child: child,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: TextStyle(
          color: context.heading,
          fontSize: 29,
          fontWeight: FontWeight.bold,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 8),
        Text(
          subtitle!,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    ],
  );
}

class AccountButton extends StatelessWidget {
  const AccountButton(this.label, this.pressed, {super.key, this.sage = false});
  final bool sage;
  final String label;
  final VoidCallback pressed;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: pressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 48),
      backgroundColor: sage ? actionSage : context.colors.primaryContainer,
      foregroundColor: sage ? onBrandSage : Colors.white,
      surfaceTintColor: sage ? Colors.transparent : null,
      shape: RoundedRectangleBorder(
        borderRadius: sage ? sageRadius : BorderRadius.circular(14),
      ),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );
}

InputDecoration accountInput(
  BuildContext context,
  String hint, {
  Widget? suffix,
}) => InputDecoration(
  hintText: hint,
  suffixIcon: suffix,
  filled: true,
  fillColor: context.colors.surface,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: context.colors.outline),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: context.heading),
  ),
);

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      label,
      style: TextStyle(
        color: context.colors.onSurfaceVariant,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
