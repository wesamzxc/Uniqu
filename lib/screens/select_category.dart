import 'package:flutter/material.dart';

class SelectCategory extends StatelessWidget {
  const SelectCategory({super.key, this.anchorRect});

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
  static const Color _cardBackground = Color(0xFFFAFCF7);
  static const Color _cardBorder = Color(0xFFC7D4C0);
  static const Color _itemText = Color(0xFF30412F);
  static const Color _cardShadow = Color(0x26212B1E);

  static const double _itemHeight = 43;
  static const double _cardPadding = 3;
  static const double _cardBorderWidth = 1;
  static const double _gapToAnchor = 8;

  // TODO: If the categories come from your backend, load them there instead of
  // using this fixed list.
  static const List<String> _categories = [
    'الكتب',
    'المستلزمات',
    'الأجهزة',
    'السكن',
    'المقتنيات الشخصية',
    'أخرى',
  ];

  void _onCategorySelected(BuildContext context, String category) {
    // Sends the chosen category back to the screen that opened this list.
    Navigator.of(context).pop(category);
  }

  void _onClose(BuildContext context) {
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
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

    final naturalHeight = _categories.length * _itemHeight +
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
          color: _cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: _cardBorderWidth, color: _cardBorder),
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
        foregroundColor: _itemText,
        minimumSize: const Size.fromHeight(_itemHeight),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 6, 0),
        alignment: AlignmentDirectional.centerStart,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
      child: Text(
        category,
        textAlign: TextAlign.start,
        style: const TextStyle(
          color: _itemText,
          fontSize: 14,
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w400,
          height: 1.40,
        ),
      ),
    );
  }
}