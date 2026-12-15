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
                key: const ValueKey('uniqu-tile'),
                child: const CustomPaint(painter: _BubblePainter()),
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

// Only draw the black and white details over the shared solid sage fill.
class _BubblePainter extends CustomPainter {
  const _BubblePainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final bubble = Path()
      ..addRRect(
        RRect.fromLTRBR(21.5, 18, 78.5, 68, const Radius.circular(11.5)),
      )
      ..moveTo(28, 67.5)
      ..lineTo(28, 80)
      ..lineTo(44, 67.5)
      ..close();
    canvas.drawPath(bubble, Paint()..color = const Color(0xff141414));
    final glyph = Path()
      ..moveTo(38.3, 33.2)
      ..lineTo(38.3, 46)
      ..cubicTo(38.3, 59.7, 61.7, 59.7, 61.7, 46)
      ..lineTo(61.7, 33.2);
    canvas.drawPath(
      glyph,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.7
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BubblePainter oldDelegate) => false;
}
