import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/appearance.dart';

class SelectCategory extends StatelessWidget {
  const SelectCategory({super.key, this.anchorRect})
    : _anchor = null,
      _selected = null;

  const SelectCategory._more(this._anchor, this._selected) : anchorRect = null;
  final BuildContext? _anchor;
  final String? _selected;

  static Future<String?> showMore(BuildContext anchor, {String? selected}) =>
      showGeneralDialog<String>(
        context: anchor,
        barrierDismissible: true,
        barrierLabel: 'إغلاق التصنيفات',
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 130),
        pageBuilder: (_, _, _) => SelectCategory._more(anchor, selected),
      );

  /// The on-screen area of the button that opened the list. When it is given,
  /// the list appears right above that button (or right below it if there is
  /// not enough room above). When it is null, the list is shown in the center.
  final Rect? anchorRect;

  /// Opens the category list on top of the current screen and returns the
  /// category the user tapped, or null if they closed it without choosing.
  ///
  /// Example:
  ///   final category = await SelectCategory.show(context, anchorRect: rect);
  ///   if (category != null) { ... }
  static Future<String?> show(BuildContext context, {Rect? anchorRect}) {
    return Navigator.of(context).push<String>(
      PageRouteBuilder<String>(
        opaque: false,
        barrierColor: Colors.transparent,
        pageBuilder: (context, animation, secondaryAnimation) =>
            SelectCategory(anchorRect: anchorRect),
      ),
    );
  }

  // Colors from the design
  static const Color _cardShadow = Color(0x26212B1E);

  static const double _itemHeight = 43;
  static const double _cardPadding = 3;
  static const double _cardBorderWidth = 1;
  static const double _gapToAnchor = 8;

  // TODO: If the categories come from your backend, load them there instead of
  // using this fixed list.
  static const _icons = {
    'الكتب': Icons.menu_book_outlined,
    'المستلزمات': Icons.edit_outlined,
    'الأجهزة': Icons.devices_outlined,
    'السكن': Icons.home_outlined,
    'المقتنيات الشخصية': Icons.backpack_outlined,
    'أخرى': Icons.grid_view_rounded,
  };
  static Iterable<String> get _categories => _icons.keys;

  void _onCategorySelected(BuildContext context, String category) {
    // Sends the chosen category back to the screen that opened this list.
    Navigator.of(context).pop(category);
  }

  void _onClose(BuildContext context) {
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    if (_anchor case final button?) return _buildMore(context, button);
    final anchor = anchorRect;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // The area around the card is transparent. Tapping it closes the list.
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _onClose(context),
          child: anchor == null
              ? _buildCentered(context)
              : _buildAnchored(context, anchor),
        ),
      ),
    );
  }

  Widget _buildMore(BuildContext context, BuildContext button) {
    final media = MediaQuery.of(context);
    if (!button.mounted) return const SizedBox.shrink();
    final box = button.findRenderObject() as RenderBox;
    final corner = box.localToGlobal(box.size.bottomLeft(Offset.zero));
    final top = corner.dy + 4;
    final leftBound = media.padding.left + 8;
    final end = media.size.width - media.padding.right - 8;
    final width = math.min(160.0, end - leftBound);
    final left = corner.dx.clamp(leftBound, math.max(leftBound, end - width));
    return Stack(
      children: [
        Positioned(
          top: top,
          left: left.toDouble(),
          width: width,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: math.max(
                0,
                media.size.height - top - media.padding.bottom - 8,
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Material(
                color: context.colors.surface,
                surfaceTintColor: Colors.transparent,
                shadowColor: Colors.black38,
                elevation: 6,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: context.colors.outline, width: 0.6),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final category in _categories)
                        _moreItem(context, category),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _moreItem(BuildContext context, String category) {
    final selected = category == _selected;
    const sage = Color(0xFF95B88B);
    const charcoal = Color(0xFF141414);
    final ink = context.dark && !selected ? Colors.white : charcoal;
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: () => _onCategorySelected(context, category),
        style: TextButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: selected ? sage : null,
          minimumSize: const Size.fromHeight(34),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Row(
          children: [
            Icon(_icons[category], size: 16, color: ink),
            const SizedBox(width: 7),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  category,
                  maxLines: 1,
                  style: TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCentered(BuildContext context) {
    return SafeArea(
      child: Center(
        child: _buildCard(
          context,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
      ),
    );
  }

  Widget _buildAnchored(BuildContext context, Rect anchor) {
    final media = MediaQuery.of(context);
    final screen = media.size;

    final naturalHeight =
        _categories.length * _itemHeight +
        2 * _cardPadding +
        2 * _cardBorderWidth;
    final spaceAbove = anchor.top - media.padding.top - _gapToAnchor;
    final spaceBelow =
        screen.height - anchor.bottom - media.padding.bottom - _gapToAnchor;

    // Above the button by default; below it only if there is no room above.
    final placeAbove = spaceAbove >= naturalHeight || spaceAbove >= spaceBelow;
    final availableHeight = placeAbove ? spaceAbove : spaceBelow;
    final maxHeight = availableHeight.clamp(0.0, naturalHeight).toDouble();

    return Stack(
      children: [
        Positioned(
          // Lines up with the right edge of the button (the start side in RTL).
          right: screen.width - anchor.right,
          top: placeAbove ? null : anchor.bottom + _gapToAnchor,
          bottom: placeAbove ? screen.height - anchor.top + _gapToAnchor : null,
          child: _buildCard(context, maxHeight: maxHeight),
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context, {required double maxHeight}) {
    return GestureDetector(
      // Stops taps on the card from closing it.
      onTap: () {},
      child: Container(
        width: 224,
        constraints: BoxConstraints(maxHeight: maxHeight),
        padding: const EdgeInsets.all(_cardPadding),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            width: _cardBorderWidth,
            color: context.colors.outline,
          ),
          boxShadow: const [
            BoxShadow(
              color: _cardShadow,
              blurRadius: 7,
              offset: Offset(0, 3),
              spreadRadius: 0,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final category in _categories)
                _buildCategoryItem(context, category),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, String category) {
    return TextButton(
      onPressed: () => _onCategorySelected(context, category),
      style: TextButton.styleFrom(
        foregroundColor: context.heading,
        minimumSize: const Size.fromHeight(_itemHeight),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 6, 0),
        alignment: AlignmentDirectional.centerStart,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
      child: Text(
        category,
        textAlign: TextAlign.start,
        style: TextStyle(
          color: context.heading,
          fontSize: 14,
          fontFamily: 'UniquTajawal',
          fontWeight: FontWeight.w400,
          height: 1.40,
        ),
      ),
    );
  }
}
