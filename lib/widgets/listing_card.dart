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

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_owned ? 13 : 10);
    return Directionality(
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
                  Expanded(
                    flex: 2,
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
                        child: Text(
                          listing.price,
                          maxLines: 1,
                          style: TextStyle(
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: context.heading,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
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
                  Text(
                    listing.price,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: context.heading,
                      fontSize: 13,
                      fontFamily: 'UniquTajawal',
                      fontWeight: FontWeight.w400,
                      height: 1.40,
                    ),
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
