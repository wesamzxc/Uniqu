import 'package:flutter/material.dart';

import '../core/appearance.dart';

const _shadow = Color(0x26212B1E);

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.onPressed,
    required this.label,
    required this.height,
    required this.icon,
    this.iconSize = 18,
    this.pinIconToLeft = false,
  }) : _isListing = false;

  const PrimaryActionButton.listing({
    super.key,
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

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: context.colors.primaryContainer,
        foregroundColor: Colors.white,
        disabledBackgroundColor: _isListing
            ? context.colors.primaryContainer
            : null,
        disabledForegroundColor: _isListing ? Colors.white : null,
        elevation: _isListing ? 0 : 3,
        shadowColor: _shadow,
        minimumSize: _isListing ? Size.fromHeight(height) : null,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      child: _buildContent(),
    );
    if (!_isListing) {
      return SizedBox(width: double.infinity, height: height, child: button);
    }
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

  Widget _buildContent() {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Colors.white,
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
      color: Colors.white,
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
