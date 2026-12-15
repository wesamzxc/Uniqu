import 'package:flutter/material.dart';

import '../core/appearance.dart';

class AppearanceButton extends StatelessWidget {
  const AppearanceButton({super.key});

  @override
  Widget build(BuildContext context) {
    final appearance = Appearance.of(context);
    return IconButton(
      tooltip: context.dark ? 'التبديل إلى الفاتح' : 'التبديل إلى الداكن',
      onPressed: () => appearance?.change(!context.dark),
      style: IconButton.styleFrom(
        backgroundColor: context.colors.surface,
        foregroundColor: context.colors.primary,
        side: BorderSide(color: context.colors.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size.square(44),
      ),
      icon: Icon(context.dark ? Icons.lightbulb : Icons.lightbulb_outline),
    );
  }
}

class AppearanceSelector extends StatelessWidget {
  const AppearanceSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final appearance = Appearance.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          children: [
            for (final dark in [false, true])
              Expanded(
                child: Semantics(
                  selected: context.dark == dark,
                  child: TextButton(
                    onPressed: () => appearance?.change(dark),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 26),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 0,
                      ),
                      backgroundColor: dark == context.dark
                          ? actionSage
                          : Colors.transparent,
                      foregroundColor: dark == context.dark
                          ? onBrandSage
                          : context.colors.onSurface,
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: sageRadius,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(dark ? 'داكن' : 'فاتح', maxLines: 1),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
