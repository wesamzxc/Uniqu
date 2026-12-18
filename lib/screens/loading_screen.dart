import 'package:flutter/material.dart';

import '../core/appearance.dart';

/// Full-screen loading page (logo, progress bar, message).
///
/// Use it on its own, or use [LoadingOverlay] to show it on top of
/// another screen while something is loading.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({
    super.key,
    this.message = 'جارٍ تحميل التطبيق…',
    this.progress,
  });

  /// The text under the progress bar.
  final String message;

  /// A value from 0.0 to 1.0 for a real progress bar (for example while
  /// uploading images). Leave it null for the moving (indeterminate) bar.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final logoAccent = context.dark ? brandSage : actionSage;
    return Scaffold(
      backgroundColor: context.canvasColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo: "uniq" + green "u"
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'uniq',
                        style: TextStyle(color: context.heading),
                      ),
                      TextSpan(
                        text: 'u',
                        style: TextStyle(color: logoAccent),
                      ),
                    ],
                    style: const TextStyle(
                      fontSize: 66,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2,
                    ),
                  ),
                  textDirection: TextDirection.ltr,
                ),
                // TODO: the Figma file also has an 80x80 icon next to the
                // logo. Export it from Figma into assets/ and add it here
                // with Image.asset('assets/your_icon.png', width: 80).
                const SizedBox(height: 22),

                // Progress bar + message
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 124,
                        height: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4,
                            backgroundColor: colors.outline,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 14,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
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

/// Shows [LoadingScreen] on top of [child] while [isLoading] is true.
///
/// While it is showing, taps are blocked. Set blockBack to false to
/// allow the user to leave while loading.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message = 'جارٍ التحميل…',
    this.progress,
    this.blockBack = true,
  });

  final bool isLoading;
  final Widget child;
  final String message;
  final double? progress;
  final bool blockBack;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading || !blockBack,
      child: Stack(
        children: [
          child,
          if (isLoading)
            Positioned.fill(
              child: AbsorbPointer(
                child: LoadingScreen(message: message, progress: progress),
              ),
            ),
        ],
      ),
    );
  }
}
