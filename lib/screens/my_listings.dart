import 'package:flutter/material.dart';
import 'package:uniqu/screens/edit_a_listing.dart';
import 'add_listing.dart';
import 'package:uniqu/main.dart';

class MyListings extends StatelessWidget {
  const MyListings({super.key});

  // Colors from the design
  static const Color _background = Color(0xFFF4F7F0);
  static const Color _primaryGreen = Color(0xFF274833);
  static const Color _divider = Color(0xFFD2DBCD);
  static const Color _iconBox = Color(0xFFE8EDDF);
  static const Color _cardBackground = Color(0xFFFFFDF7);
  static const Color _cardTitle = Color(0xFF242B24);
  static const Color _cardPrice = Color(0xFF586656);
  static const Color _buttonBackground = Color(0xFF384638);

  // TODO: Replace with real data from your backend (list of the user's listings).
  static const String _sampleTitle = 'للبيع مجموعة أردوينو Arduino Uno كامل';
  static const String _samplePrice = '١٥٠ ريال';
  static const String _sampleImageUrl = 'https://placehold.co/93x75';

  void _onTopButtonPressed(BuildContext context) {
    // TODO: Navigate back / open the screen this button should lead to.
  }

  void _onAddListingPressed(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddListing()),
    );
  }

  void _onListingPressed(BuildContext context) {
    // TODO: Pass the selected listing to the edit screen once it accepts data.
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EditListing()),
    );

  }




  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 7),
                child: _buildHeader(context),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(height: 1, thickness: 1, color: _divider),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إعلاناتي',
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          color: _primaryGreen,
                          fontSize: 29,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w700,
                          height: 1.40,
                        ),
                      ),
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
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: _buildAddButton(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // In RTL the first child sits on the right; the logo stays on the left.
    return Row(
      children: [
        Material(
          color: _iconBox,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _onTopButtonPressed(context),
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Center(
                // TODO: The Figma icon came through empty. Replace with the icon
                // from your design.
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 24,
                  color: _primaryGreen,
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        const Text(
          'Uniqu',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: _primaryGreen,
            fontSize: 25,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            height: 1.40,
          ),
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

  Widget _buildAddButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26212B1E),
            blurRadius: 7,
            offset: Offset(0, 3),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () => _onAddListingPressed(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: _buttonBackground,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'إضافة إعلان جديد',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
            height: 1.40,
          ),
        ),
      ),
    );
  }
}