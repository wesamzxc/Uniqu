import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';

class UniquWordmark extends StatelessWidget {
  const UniquWordmark({
    super.key,
    this.size = 30,
    this.height,
    this.textScaler,
    this.textAlign,
  });

  final double size;
  final double? height;
  final TextScaler? textScaler;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final word = Padding(
      padding: EdgeInsets.symmetric(horizontal: size * 0.23),
      child: Transform.scale(
        scaleX: 1.17,
        scaleY: 1,
        child: Text.rich(
          const TextSpan(
            text: 'uniq',
            children: [
              TextSpan(
                text: 'u',
                style: TextStyle(color: actionSage),
              ),
            ],
          ),
          textDirection: TextDirection.ltr,
          textScaler: textScaler,
          textAlign: textAlign,
          style: TextStyle(
            color: context.dark ? Colors.white : const Color(0xFF141414),
            letterSpacing: -size * 0.02,
            fontSize: size,
            fontFamily: 'UniquLogo',
            fontWeight: FontWeight.w900,
            height: height,
          ),
        ),
      ),
    );
    final logo = SizedBox(
      width: size * 4.65,
      height: size * 1.45,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(
            child: FittedBox(fit: BoxFit.contain, child: word),
          ),
          SizedBox(width: size * 0.27),
          ClipRRect(
            borderRadius: BorderRadius.circular(size * .28),
            child: SizedBox.square(
              dimension: size * 1.21,
              child: ColoredBox(
                color: actionSage,
                child: Transform.scale(
                  scale: 1.12,
                  child: ClipPath(
                    clipper: const _BubbleClipper(),
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      excludeFromSemantics: true,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final route = ModalRoute.of(context)?.settings.name;
    if (BackendScope.maybeOf(context)?.account?.verified != true ||
        route == loginRoute ||
        route == registerRoute ||
        route == marketRoute) {
      return logo;
    }
    return InkWell(
      onTap: () =>
          Navigator.of(context)
              .pushNamedAndRemoveUntil(marketRoute, (_) => false),
      child: logo,
    );
  }
}

// Keep the original glyph and bubble, with a flat sage tile behind them.
class _BubbleClipper extends CustomClipper<Path> {
  const _BubbleClipper();
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..addRRect(
        RRect.fromLTRBR(
          .245 * w,
          .215 * h,
          .755 * w,
          .664 * h,
          Radius.circular(.104 * w),
        ),
      )
      ..moveTo(.305 * w, .664 * h)
      ..lineTo(.305 * w, .77 * h)
      ..lineTo(.441 * w, .664 * h)
      ..close();
  }

  @override
  bool shouldReclip(_BubbleClipper oldClipper) => false;
}
