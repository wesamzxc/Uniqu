import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../models/market_listing.dart';
import 'product_gallery.dart';

class ListingCard extends StatelessWidget {
  const ListingCard.market(this.listing, {super.key}) : _owned = false;
  const ListingCard.owned(this.listing, {super.key}) : _owned = true;

  final MarketListing listing;
  final bool _owned;

  Widget _buildPriceText(
    BuildContext context, {
    required double numberSize,
    required double currencySize,
    required FontWeight numberWeight,
    String? fontFamily,
    TextAlign? textAlign,
    int? maxLines,
  }) {
    final numericPrice = listing.price.replaceAll('ريال', '').trim();
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: numericPrice,
            style: TextStyle(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: context.heading,
              fontSize: numberSize,
              fontFamily: fontFamily,
              fontWeight: numberWeight,
              height: 1.4,
            ),
          ),
          const TextSpan(text: ' '),
          TextSpan(
            text: 'ريال',
            style: TextStyle(
              color: _owned ? context.colors.onSurfaceVariant : context.heading,
              fontSize: currencySize,
              fontFamily: fontFamily,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
      maxLines: maxLines,
      textAlign: textAlign,
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_owned ? 13 : 16);
    return _HoverBorder(
      radius: radius,
      market: !_owned,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          clipBehavior: _owned ? Clip.none : Clip.antiAlias,
          color: context.colors.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: context.colors.outline),
            borderRadius: radius,
          ),
          child: InkWell(
            borderRadius: _owned ? radius : null,
            onTap: () => Navigator.of(context).pushNamed(
              _owned ? editListingRoute : listingDetailsRoute,
              arguments: listing,
            ),
            child: _owned ? _row(context) : _grid(context),
          ),
        ),
      ),
    );
  }

  Widget _grid(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 120,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pixelRatio = MediaQuery.devicePixelRatioOf(context);
            return ProductPhoto(
              listing,
              fit: BoxFit.cover,
              // Decode at one dimension so portrait images keep their aspect ratio.
              cacheWidth: (constraints.maxWidth * pixelRatio).round(),
            );
          },
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Text(
                  listing.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  Expanded(
                    flex: 3,
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Flexible(
                          child: Text(
                            listing.branch,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.colors.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Transform.translate(
                          offset: const Offset(0, -2),
                          child: Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    flex: 3,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _buildPriceText(
                          context,
                          numberSize: 15,
                          currencySize: 10,
                          numberWeight: FontWeight.w700,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _row(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return Padding(
      // start = right side in RTL (where the image is)
      padding: const EdgeInsetsDirectional.fromSTEB(8, 7, 12, 7),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 93,
                height: 75,
                child: ProductPhoto(
                  listing,
                  cacheWidth: (93 * pixelRatio).round(),
                  cacheHeight: (75 * pixelRatio).round(),
                ),
              ),
            ),
            const SizedBox(width: 17),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1, bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: context.colors.onSurface,
                        fontSize: 14,
                        fontFamily: 'UniquTajawal',
                        fontWeight: FontWeight.w700,
                        height: 1.36,
                      ),
                    ),
                    _buildPriceText(
                      context,
                      numberSize: 13,
                      currencySize: 9.5,
                      numberWeight: FontWeight.w400,
                      fontFamily: 'UniquTajawal',
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverBorder extends StatefulWidget {
  const _HoverBorder({
    required this.radius,
    required this.market,
    required this.child,
  });
  final bool market;
  final BorderRadius radius;
  final Widget child;
  @override
  State<_HoverBorder> createState() => _HoverBorderState();
}

class _HoverBorderState extends State<_HoverBorder> {
  bool hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => hovered = true),
    onExit: (_) => setState(() => hovered = false),
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: widget.radius,
        border: hovered
            ? Border.all(
                color: widget.market
                    ? const Color(0xff95b88b)
                    : context.colors.primary,
                width: widget.market ? 1 : 2,
              )
            : null,
      ),
      child: widget.market
          ? DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: widget.radius,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0611281A),
                    offset: Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: widget.child,
            )
          : widget.child,
    ),
  );
}
