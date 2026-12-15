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
              color: context.colors.onSurfaceVariant,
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
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          clipBehavior: _owned ? Clip.none : Clip.antiAlias,
          color: context.colors.surface,
          elevation: _owned ? 0 : 1,
          shadowColor: Colors.black12,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            side: _owned
                ? BorderSide(color: context.colors.outline)
                : BorderSide.none,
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
      SizedBox(height: 115, child: ProductPhoto(listing)),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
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
                    fontWeight: FontWeight.w700,
                    height: 1.29,
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 13,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: 3,
                    child: Text(
                      listing.branch,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.colors.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.4,
                      ),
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

  Widget _row(BuildContext context) => Padding(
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
              child: ProductPhoto(listing),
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

class _HoverBorder extends StatefulWidget {
  const _HoverBorder({required this.radius, required this.child});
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
            ? Border.all(color: context.colors.primary, width: 2)
            : null,
      ),
      child: widget.child,
    ),
  );
}
