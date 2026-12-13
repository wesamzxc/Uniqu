import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/market_listing.dart';

const _background = Color(0xFFF4F7F0);
const _green = Color(0xFF30412F);
const _text = Color(0xFF232321);
const _muted = Color(0xFF586456);
const _border = Color(0xFFDDDCD0);

class ListingDetails extends StatelessWidget {
  const ListingDetails({super.key, required this.listing});

  final MarketListing? listing;

  Future<void> _copyPhone(BuildContext context, String phone) async {
    try {
      await Clipboard.setData(ClipboardData(text: phone));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم نسخ رقم البائع')));
    } on PlatformException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر نسخ الرقم، حاول مجددًا')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = listing;
    // TODO: Bundle Inter for the export's exact Latin typography. Arabic uses
    // the app's bundled Tajawal, matching the rest of the marketplace.
    return Theme(
      data: ThemeData(
        fontFamily: 'UniquTajawal',
        colorScheme: ColorScheme.fromSeed(seedColor: _green),
        scaffoldBackgroundColor: _background,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    children: [
                      _buildHeader(context),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Divider(height: 1, color: Color(0xFFD2DBCD)),
                      ),
                      Expanded(
                        child: item == null
                            ? const Center(
                                child: Text(
                                  'الإعلان غير متاح',
                                  style: TextStyle(color: _text, fontSize: 18),
                                ),
                              )
                            : SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  4,
                                  14,
                                  20,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildGallery(item),
                                    const SizedBox(height: 12),
                                    _buildTitleAndPrice(context, item),
                                    const SizedBox(height: 12),
                                    Text(
                                      item.description.isEmpty
                                          ? 'لم يُضف وصف للإعلان'
                                          : item.description,
                                      style: const TextStyle(
                                        color: _text,
                                        fontSize: 15,
                                        height: 1.33,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    _buildInfoCard(
                                      label: 'موقع الاستلام',
                                      value: item.pickupLocation.isEmpty
                                          ? item.branch
                                          : item.pickupLocation,
                                      icon: Icons.location_on_outlined,
                                    ),
                                    const SizedBox(height: 10),
                                    _buildInfoCard(
                                      label: 'البائع',
                                      value: item.sellerName.isEmpty
                                          ? 'غير محدد'
                                          : item.sellerName,
                                      icon: Icons.person_outline,
                                      badge: item.sellerUniversity,
                                    ),
                                    const SizedBox(height: 36),
                                    _buildContact(context, item.sellerPhone),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 5, 14, 7),
    child: Row(
      children: [
        IconButton.filled(
          tooltip: 'رجوع',
          onPressed: () => Navigator.of(context).maybePop(),
          style: IconButton.styleFrom(
            fixedSize: const Size(46, 46),
            backgroundColor: const Color(0xFFE8EDDF),
            foregroundColor: _green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.arrow_back),
        ),
        const Spacer(),
        const Text(
          'Uniqu',
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: Color(0xFF21452D),
            fontFamily: 'Roboto',
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _buildGallery(MarketListing item) => SizedBox(
    height: 285,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final urls = item.imageUrls;
        // TODO: Replace placeholder panels with the real photos. The export only
        // supplies placehold.co URLs; no product image assets were attached.
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: urls.isEmpty ? 2 : urls.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (_, index) => SizedBox(
            width: urls.length == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - 10) / 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: const Color(0xFFE5EBE0),
                child: urls.isEmpty
                    ? _photoPlaceholder(item)
                    : Image.network(
                        urls[index],
                        fit: BoxFit.contain,
                        semanticLabel: 'صورة المنتج ${index + 1}',
                        errorBuilder: (_, _, _) => _photoPlaceholder(item),
                      ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _photoPlaceholder(MarketListing item) => Center(
    child: Icon(item.placeholder, size: 56, color: const Color(0xFF9AAE8B)),
  );

  Widget _buildTitleAndPrice(BuildContext context, MarketListing item) {
    final title = Semantics(
      header: true,
      child: Text(
        item.detailTitle ?? item.title,
        style: const TextStyle(
          color: _text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.33,
        ),
      ),
    );
    final price = Container(
      constraints: const BoxConstraints(minWidth: 110, minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EDDF),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'السعر',
            style: TextStyle(
              color: _muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          Text(
            item.price,
            style: const TextStyle(
              color: _green,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    if (MediaQuery.textScalerOf(context).scale(18) > 24) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [title, const SizedBox(height: 12), price],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: title),
        const SizedBox(width: 8),
        SizedBox(width: 110, child: price),
      ],
    );
  }

  Widget _buildInfoCard({
    required String label,
    required String value,
    required IconData icon,
    String badge = '',
  }) => Container(
    constraints: const BoxConstraints(minHeight: 70),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        _iconTile(icon, const Color(0xFFEAEDE6), _green, 44),
        const SizedBox(width: 14),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final texts = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF232C24),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ],
              );
              if (badge.isEmpty) return texts;
              final university = Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAEDE6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: _green,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              );
              if (constraints.maxWidth < 260 ||
                  MediaQuery.textScalerOf(context).scale(13) > 18) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [texts, const SizedBox(height: 6), university],
                );
              }
              return Row(
                children: [
                  Expanded(child: texts),
                  const SizedBox(width: 8),
                  university,
                ],
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _buildContact(BuildContext context, String phone) {
    final number = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'رقم البائع',
          style: TextStyle(color: Color(0xFFDFE6D9), fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 2),
        Text(
          phone.isEmpty ? 'غير متاح' : phone,
          textDirection: TextDirection.ltr,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Roboto',
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
    final copy = TextButton.icon(
      onPressed: phone.isEmpty ? null : () => _copyPhone(context, phone),
      icon: const Icon(Icons.copy_outlined, size: 18),
      label: const Text('نسخ'),
      style: TextButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: _green,
        disabledForegroundColor: _muted,
        minimumSize: const Size(84, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(
          fontFamily: 'UniquTajawal',
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 75),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF384638),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26212B1E),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 320 ||
              MediaQuery.textScalerOf(context).scale(21) > 28) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [number, const SizedBox(height: 12), copy],
            );
          }
          return Row(
            children: [
              _iconTile(
                Icons.phone_outlined,
                const Color(0xFF4D5D4A),
                Colors.white,
                43,
              ),
              const SizedBox(width: 12),
              Expanded(child: number),
              const SizedBox(width: 8),
              copy,
            ],
          );
        },
      ),
    );
  }

  Widget _iconTile(
    IconData icon,
    Color background,
    Color foreground,
    double size,
  ) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Icon(icon, color: foreground, size: 22),
  );
}
