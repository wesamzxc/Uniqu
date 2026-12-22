import 'package:flutter/material.dart';

import '../core/appearance.dart';
import 'appearance_controls.dart';
import 'hamburger_menu.dart';
import 'uniqu_wordmark.dart';

class ListingHeader extends StatelessWidget {
  const ListingHeader({super.key});

  @override
  Widget build(BuildContext context) => const AppHeader(showMenu: true);
}

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.showMenu,
    this.showAppearance = false,
  });

  final bool showMenu;
  final bool showAppearance;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          SizedBox(
            width: 48,
            child: showMenu
                ? Builder(
                    builder: (anchor) => IconButton(
                      tooltip: 'فتح القائمة',
                      onPressed: () => HamburgerMenu.show(anchor),
                      icon: Icon(Icons.menu, color: context.heading),
                    ),
                  )
                : null,
          ),
          const Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: UniquWordmark(
                  size: 24,
                  textScaler: TextScaler.noScaling,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: showAppearance ? const AppearanceButton() : null,
          ),
        ],
      ),
    ),
  );
}

class ListingHeaderDivider extends StatelessWidget {
  const ListingHeaderDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 20),
    child: Divider(height: 1, thickness: 1, color: context.colors.outline),
  );
}
