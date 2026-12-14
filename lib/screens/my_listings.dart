import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../models/demo_accounts.dart';
import '../models/market_listing.dart';
import '../widgets/listing_card.dart';
import '../widgets/listing_page.dart';
import '../widgets/primary_action_button.dart';

class MyListings extends StatelessWidget {
  const MyListings({super.key});

  void _onAddListingPressed(BuildContext context) {
    Navigator.of(context).pushNamed(addListingRoute);
  }

  @override
  Widget build(BuildContext context) {
    return ListingPage(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: PrimaryActionButton.listing(
          label: 'إضافة إعلان جديد',
          onPressed: () => _onAddListingPressed(context),
        ),
      ),
      title: 'إعلاناتي',
      children: [
        const SizedBox(height: 70),
        Text(
          'معروض للبيع',
          textAlign: TextAlign.start,
          style: TextStyle(
            color: context.heading,
            fontSize: 18,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
            height: 1.40,
          ),
        ),
        const SizedBox(height: 18),
        for (final item
            in DemoAccounts.current?.listings ?? const <MarketListing>[]) ...[
          ListingCard.owned(item),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
