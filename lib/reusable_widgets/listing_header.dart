import 'package:flutter/material.dart';

import 'hamburger_menu.dart';
import 'uniqu_wordmark.dart';

class ListingHeader extends StatelessWidget {
  const ListingHeader({super.key, this.menuIcon = Icons.menu});

  final IconData menuIcon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 5, 20, 7),
    child: Row(
      children: [
        Material(
          color: const Color(0xFFE8EDDF),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => HamburgerMenu.show(context),
            child: SizedBox.square(
              dimension: 46,
              child: Icon(
                menuIcon,
                size: 24,
                color: const Color(0xFF274833),
                textDirection: TextDirection.ltr,
              ),
            ),
          ),
        ),
        const Spacer(),
        const UniquWordmark(color: Color(0xFF274833), size: 25, height: 1.4),
      ],
    ),
  );
}

class ListingHeaderDivider extends StatelessWidget {
  const ListingHeaderDivider({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20),
    child: Divider(height: 1, thickness: 1, color: Color(0xFFD2DBCD)),
  );
}
