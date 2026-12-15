import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../models/market_listing.dart';
import '../widgets/listing_card.dart';
import '../widgets/listing_page.dart';
import '../widgets/primary_action_button.dart';

class MyListings extends StatefulWidget {
  const MyListings({super.key});

  @override
  State<MyListings> createState() => _MyListingsState();
}

class _MyListingsState extends State<MyListings> {
  late final _listings = BackendScope.of(context).watchMyListings();

  void _onAddListingPressed(BuildContext context) {
    Navigator.of(context).pushNamed(addListingRoute);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<MarketListing>>(
    stream: _listings,
    builder: (context, snapshot) => _buildListings(context, snapshot),
  );

  Widget _buildListings(
    BuildContext context,
    AsyncSnapshot<List<MarketListing>> snapshot,
  ) {
    return ListingPage(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: PrimaryActionButton.listing(
          sageColor: brandSage,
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
        if (snapshot.connectionState == ConnectionState.waiting)
          const Center(child: CircularProgressIndicator())
        else if (snapshot.hasError)
          const Text('تعذّر تحميل إعلاناتك.')
        else if (snapshot.data?.isEmpty == true)
          const Text('لم تنشر أي إعلانات بعد.'),
        for (final item in snapshot.data ?? const <MarketListing>[]) ...[
          ListingCard.owned(item),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
