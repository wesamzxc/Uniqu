import 'package:flutter/material.dart';

import '../core/appearance.dart';
import 'hamburger_menu.dart';
import 'uniqu_wordmark.dart';

class ListingHeader extends StatelessWidget {
  const ListingHeader({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 5, 20, 7),
    child: Row(
      children: [
        Material(
          color: context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          child: Builder(
            builder: (anchor) => InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => HamburgerMenu.show(anchor),
              child: Tooltip(
                message: 'فتح القائمة',
                child: SizedBox.square(
                  dimension: 46,
                  child: Icon(
                    Icons.menu,
                    size: 24,
                    color: context.heading,
                    textDirection: TextDirection.ltr,
                  ),
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        const UniquWordmark(size: 25, height: 1.4),
      ],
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
