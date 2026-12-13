import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../reusable_widgets/listing_page.dart';
import '../reusable_widgets/primary_action_button.dart';

class MyListings extends StatelessWidget {
  const MyListings({super.key});

  // Colors from the design
  static const Color _primaryGreen = Color(0xFF274833);
  static const Color _iconBox = Color(0xFFE8EDDF);
  static const Color _cardBackground = Color(0xFFFFFDF7);
  static const Color _cardTitle = Color(0xFF242B24);
  static const Color _cardPrice = Color(0xFF586656);

  // TODO: Replace with real data from your backend (list of the user's listings).
  static const String _sampleTitle = 'للبيع مجموعة أردوينو Arduino Uno كامل';
  static const String _samplePrice = '١٥٠ ريال';
  static const String _sampleImageUrl = 'https://placehold.co/93x75';

  void _onAddListingPressed(BuildContext context) {
    Navigator.of(context).pushNamed(addListingRoute);
  }

  void _onListingPressed(BuildContext context) {
    // TODO: Pass the selected listing to the edit screen once it accepts data.
    Navigator.of(context).pushNamed(editListingRoute);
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
        const Text(
          'معروض للبيع',
          textAlign: TextAlign.start,
          style: TextStyle(
            color: _primaryGreen,
            fontSize: 18,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
            height: 1.40,
          ),
        ),
        const SizedBox(height: 18),
        // TODO: Build this from your listings list (e.g. a loop over
        // the data returned by the backend) instead of one sample card.
        _buildListingCard(
          context,
          title: _sampleTitle,
          price: _samplePrice,
          imageUrl: _sampleImageUrl,
        ),
      ],
    );
  }

  Widget _buildListingCard(
    BuildContext context, {
    required String title,
    required String price,
    required String imageUrl,
  }) {
    return Material(
      color: _cardBackground,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => _onListingPressed(context),
        child: Padding(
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
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const ColoredBox(color: _iconBox),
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
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                            color: _cardTitle,
                            fontSize: 14,
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w700,
                            height: 1.36,
                          ),
                        ),
                        Text(
                          price,
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                            color: _cardPrice,
                            fontSize: 13,
                            fontFamily: 'Tajawal',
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
        ),
      ),
    );
  }
}
