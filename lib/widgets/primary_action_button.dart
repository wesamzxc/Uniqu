import 'package:flutter/material.dart';

import '../core/appearance.dart';

const _shadow = Color(0x26212B1E);

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    this.sageColor,
    required this.onPressed,
    required this.label,
    required this.height,
    required this.icon,
    this.iconSize = 18,
    this.pinIconToLeft = false,
  }) : _isListing = false;

  const PrimaryActionButton.listing({
    super.key,
    this.sageColor,
    required this.onPressed,
    required this.label,
  }) : _isListing = true,
       height = 48,
       icon = null,
       iconSize = 18,
       pinIconToLeft = false;

  final VoidCallback? onPressed;
  final String label;
  final double height;
  final IconData? icon;
  final double iconSize;
  final bool pinIconToLeft;
  final bool _isListing;
  final Color? sageColor;
  bool get sage => sageColor != null;

  @override
  Widget build(BuildContext context) {
    final radius = sage ? sageRadius : BorderRadius.circular(14);
    final background = sageColor ?? context.colors.primaryContainer;
    final foreground = sage ? onBrandSage : Colors.white;
    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: _isListing ? background : null,
        disabledForegroundColor: _isListing ? foreground : null,
        elevation: _isListing || sage ? 0 : 3,
        surfaceTintColor: sage ? Colors.transparent : null,
        shadowColor: sage ? Colors.transparent : _shadow,
        minimumSize: _isListing ? Size.fromHeight(height) : null,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      child: _buildContent(foreground),
    );
    if (!_isListing) {
      return SizedBox(width: double.infinity, height: height, child: button);
    }
    if (sage) return button;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: _shadow, blurRadius: 7, offset: Offset(0, 3)),
        ],
      ),
      child: button,
    );
  }

  Widget _buildContent(Color foreground) {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: foreground,
        fontSize: 16,
        fontFamily: 'UniquTajawal',
        fontWeight: FontWeight.w700,
        height: _isListing ? 1.4 : null,
      ),
    );
    final iconData = icon;
    if (iconData == null) return text;
    final actionIcon = Icon(
      iconData,
      color: foreground,
      size: iconSize,
      textDirection: TextDirection.ltr,
    );
    if (pinIconToLeft) {
      return Stack(
        alignment: Alignment.center,
        children: [
          text,
          Align(alignment: Alignment.centerLeft, child: actionIcon),
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [text, const SizedBox(width: 8), actionIcon],
    );
  }
}
