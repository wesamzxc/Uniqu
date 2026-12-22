import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import 'listing_header.dart';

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
                AppHeader(
                  showMenu:
                      menu ||
                      BackendScope.maybeOf(context)?.account?.verified == true,
                ),
                const ListingHeaderDivider(),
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
  const PageHeading(this.title, {super.key, this.subtitle, this.color});
  final Color? color;
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: TextStyle(
          color: color ?? context.heading,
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
  const AccountButton(
    this.label,
    this.pressed, {
    required this.icon,
    super.key,
    this.sage = false,
  });
  final IconData icon;
  final bool sage;
  final String label;
  final VoidCallback pressed;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    icon: Icon(icon, size: 20),
    onPressed: pressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 48),
      backgroundColor: actionSage,
      foregroundColor: onBrandSage,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: sage ? sageRadius : BorderRadius.circular(14),
      ),
    ),
    label: Text(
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
