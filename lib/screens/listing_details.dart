import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/appearance.dart';
import '../models/listing_input.dart';
import '../models/market_listing.dart';
import '../widgets/app_notice.dart';
import '../widgets/listing_header.dart';
import '../widgets/product_gallery.dart';
import 'loading_screen.dart';

class ListingDetails extends StatefulWidget {
  const ListingDetails({super.key, required this.listing});

  final MarketListing? listing;

  @override
  State<ListingDetails> createState() => _ListingDetailsState();
}

class _ListingDetailsState extends State<ListingDetails> {
  bool _started = false;
  bool _loadingImages = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final urls = widget.listing?.imageUrls ?? const <String>[];
    if (urls.isEmpty) return;

    _loadingImages = true;
    unawaited(_precacheImages(urls));
  }

  Future<void> _precacheImages(List<String> urls) async {
    try {
      await Future.wait([
        for (final url in urls)
          precacheImage(productImage(url), context).catchError((_) {}),
      ]).timeout(const Duration(seconds: 10));
    } catch (_) {
      // A failed or slow image must never block the page.
    } finally {
      if (mounted) setState(() => _loadingImages = false);
    }
  }

  Future<void> _copyPhone(BuildContext context, String phone) async {
    try {
      await Clipboard.setData(ClipboardData(text: phone));
      if (!context.mounted) return;
      showNotice(context, 'تم نسخ رقم البائع');
    } on PlatformException {
      if (!context.mounted) return;
      showNotice(
        context,
        'تعذّر نسخ الرقم، حاول مجددًا',
        kind: NoticeKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.listing;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: context.systemBars,
        child: LoadingOverlay(
          isLoading: _loadingImages,
          message: 'جارٍ تحميل الصور…',
          blockBack: false,
          child: Scaffold(
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    children: [
                      const ListingHeader(),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Divider(
                          height: 1,
                          color: context.colors.outline,
                        ),
                      ),
                      Expanded(
                        child: item == null
                            ? Center(
                                child: Text(
                                  'الإعلان غير متاح',
                                  style: TextStyle(
                                    color: context.colors.onSurface,
                                    fontSize: 18,
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    ProductGallery(item),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          const SizedBox(height: 12),
                                          _buildTitleAndPrice(context, item),
                                          const SizedBox(height: 12),
                                          Text(
                                            item.description.isEmpty
                                                ? 'لم يُضف وصف للإعلان'
                                                : item.description,
                                            style: TextStyle(
                                              color: context.colors.onSurface,
                                              fontSize: 15,
                                              height: 1.33,
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          _buildInfoCard(
                                            context,
                                            label: 'موقع الاستلام',
                                            value: item.pickupLocation.isEmpty
                                                ? item.branch
                                                : item.pickupLocation,
                                            icon: Icons.location_on_outlined,
                                          ),
                                          const SizedBox(height: 10),
                                          _buildInfoCard(
                                            context,
                                            label: 'البائع',
                                            value: item.sellerName.isEmpty
                                                ? 'غير محدد'
                                                : item.sellerName,
                                            icon: Icons.person_outline,
                                            badge: item.sellerUniversity,
                                          ),
                                          const SizedBox(height: 36),
                                          _buildContact(
                                            context,
                                            item.sellerPhone,
                                          ),
                                        ],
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
          ),
        ),
      ),
    );
  }

  Widget _buildTitleAndPrice(BuildContext context, MarketListing item) {
    final numericPrice = item.price.replaceAll('ريال', '').trim();

    final title = Semantics(
      header: true,
      child: Text(
        item.detailTitle ?? item.title,
        style: TextStyle(
          color: context.colors.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.33,
        ),
      ),
    );
    final priceColor = context.dark ? Colors.white : const Color(0xFF102719);
    final price = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        border: Border.all(color: context.colors.outline),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: numericPrice,
              style: TextStyle(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: priceColor,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const TextSpan(text: ' '),
            TextSpan(
              text: 'ريال',
              style: TextStyle(
                color: priceColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
    if (MediaQuery.textScalerOf(context).scale(18) > 24) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, const SizedBox(height: 12), price],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: title),
        const SizedBox(width: 10),
        price,
      ],
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    String badge = '',
    Widget? phoneAction,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 70),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border.all(color: context.colors.outline),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        _iconTile(
          icon,
          phoneAction == null
              ? context.colors.surfaceContainerHighest
              : const Color(0xFF95B88B),
          phoneAction == null ? context.heading : const Color(0xFF141414),
          44,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final texts = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  if (phoneAction != null)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        value,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.colors.onSurface,
                          fontFamily: 'Roboto',
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    )
                  else
                    Text(
                      value,
                      style: TextStyle(
                        color: context.colors.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                ],
              );
              if (badge.isEmpty && phoneAction == null) return texts;
              final trailing =
                  phoneAction ??
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: context.heading,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  );
              if (constraints.maxWidth < (phoneAction == null ? 260 : 224) ||
                  MediaQuery.textScalerOf(context).scale(13) > 18) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [texts, const SizedBox(height: 6), trailing],
                );
              }
              return Row(
                children: [
                  Expanded(child: texts),
                  const SizedBox(width: 8),
                  trailing,
                ],
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _buildContact(BuildContext context, String phone) {
    final digits = toLatinDigits(phone);
    return _buildInfoCard(
      context,
      label: 'رقم البائع',
      value: digits.isEmpty ? 'غير متاح' : formatPhone(digits),
      icon: Icons.phone_outlined,
      phoneAction: TextButton.icon(
        onPressed: digits.isEmpty ? null : () => _copyPhone(context, digits),
        icon: const Icon(Icons.copy_outlined, size: 17),
        label: const Text('نسخ'),
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFF95B88B),
          foregroundColor: const Color(0xFF141414),
          disabledBackgroundColor: context.colors.surfaceContainerHighest,
          disabledForegroundColor: context.colors.onSurfaceVariant,
          minimumSize: const Size(78, 38),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(
            fontFamily: 'UniquTajawal',
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          shape: const StadiumBorder(),
        ),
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
